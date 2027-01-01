#!/usr/bin/env bash
# Read a web server version with an auxiliary module
# Tool: msfconsole | Chapter: 24
# Author: Dena Abu Laila - github.com/denaabulaila
# Ethical Hacking Diploma
# For authorised training only.
#
# This file works alone: no other file is needed.
#   bash metasploit.sh             run the exercise
#   bash metasploit.sh --install   install only this tool (Kali Linux)
set -uo pipefail

# ---------- setup ----------
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
if [ -f "$HERE/../lab.sh" ]; then OUT=$(cd "$HERE/.." && pwd)/results; else OUT="$HERE/results"; fi
ME="bash ${0/#$PWD\//}"
LABS="$OUT/files"       # training files of this exercise are written here
LAB_NET="${LAB_NET:-192.168.56.0/24}"      # your isolated host-only network
SITE=http://127.0.0.1:8080                 # local training site
export PYTHONDONTWRITEBYTECODE=1
if [ -t 1 ]; then B=$'\e[1;36m'; Y=$'\e[33m'; R=$'\e[31m'; N=$'\e[0m'; else B=; Y=; R=; N=; fi

banner() {
  printf '%s\n' "$B============================================================" \
    "  Ethical Hacking Diploma  |  Author: Dena Abu Laila" \
    "  Chapter $1: $2" \
    "============================================================$N"
}
note() { printf '%s\n' "${Y}[*] $*$N" >&2; }
die()  { printf '%s\n' "${R}[!] $*$N" >&2; exit 1; }
show() {    # print a command the student can copy, then run it
  local a line=
  for a in "$@"; do
    case "$a" in as_root) a=sudo ;; ''|*[!A-Za-z0-9_./:=,@%+-]*) a="'$a'" ;; esac
    line+=" $a"
  done
  printf '\n%s$%s%s\n' "$B" "$line" "$N" >&2; "$@"
}
as_root() { if [ "$(id -u)" = 0 ]; then "$@"; else sudo "$@"; fi; }
need() { command -v "$1" >/dev/null 2>&1 || die "$1 is not installed. Run: sudo apt install ${2:-$1}"; }
lab_only() {
  python3 - "$1" "$LAB_NET" <<'PY' || die "Target refused: $1. Allowed: 127.0.0.0/8 and $LAB_NET. For another private lab network: LAB_NET=10.0.5.0/24 $ME"
import ipaddress, sys
try:
    target, lab = (ipaddress.ip_network(x, strict=False) for x in sys.argv[1:3])
    local = ipaddress.ip_network("127.0.0.0/8")
    private = [ipaddress.ip_network(n) for n in ("10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16")]
    ok = target.subnet_of(local) or (target.subnet_of(lab) and any(lab.subnet_of(p) for p in private))
except (ValueError, TypeError):
    ok = False
sys.exit(not ok)
PY
}
PIDS=()
cleanup() { [ ${#PIDS[@]} -eq 0 ] || kill "${PIDS[@]}" 2>/dev/null; }
trap cleanup EXIT
serve() {   # file, url, text that proves it is our page
  if curl -s -m 3 "$2" | grep -q "$3"; then note "Training server already running: $2"; return; fi
  if curl -s -m 3 -o /dev/null "$2"; then die "Another program is using $2. Stop it first."; fi
  python3 "$LABS/$1" >/dev/null 2>&1 & PIDS+=($!)
  for _ in $(seq 25); do curl -s -m 2 "$2" | grep -q "$3" && { note "Training server started: $2"; return; }; sleep 0.2; done
  die "Could not start $1"
}
start_site() { need curl; serve lab_site.py "$SITE/" "Zarqa Training Portal"; }

banner 24 "Read a web server version with an auxiliary module"
case "${1:-}" in
  --install) grep -qi '^ID=kali' /etc/os-release || die "The installer is for Kali Linux."
    note "Packages: metasploit-framework curl. apt shows the size and asks before it installs."
    show as_root apt-get update && show as_root apt-get install metasploit-framework curl; exit ;;
  -h|--help) sed -n '2,10s/^# \{0,1\}//p' "${BASH_SOURCE[0]}"; exit ;;
esac
mkdir -p "$OUT" "$LABS" || die "Cannot write to $OUT"

# ---------- training files ----------
cat > "$LABS/lab_site.py" <<'EOF_LAB'
# Author: Dena Abu Laila - github.com/denaabulaila
"""Small training web site for whatweb, nikto, gobuster, cewl and hydra. Runs on 127.0.0.1 only."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs

USERS = {"student": "zarqa2026"}          # weak on purpose, exists only in this lab

HOME = """<!DOCTYPE html><html><head><title>Lab Portal</title>
<meta name="generator" content="LabCMS 1.0"></head><body><h1>Zarqa Training Portal</h1>
<p>Welcome to the networking laboratory. Students practice scanning, passwords and defence.</p>
<a href="/about">About</a> <a href="/login">Login</a></body></html>"""
ABOUT = """<!DOCTYPE html><html><head><title>About</title></head><body><h1>About the laboratory</h1>
<p>Courses: cybersecurity, forensics, cryptography. Mascot: falcon. Building: Petra.</p></body></html>"""
FORM = """<!DOCTYPE html><html><head><title>Login</title></head><body><h1>Login</h1>{msg}
<form method="post" action="/login"><input name="username"><input name="password" type="password">
<button>Login</button></form></body></html>"""
PAGES = {
    "/": HOME, "/index.html": HOME, "/about": ABOUT, "/login": FORM.format(msg=""),
    "/robots.txt": "User-agent: *\nDisallow: /backup/\nDisallow: /admin\n",
    "/backup/": "<html><head><title>Index of /backup</title></head><body><h1>Index of /backup</h1>"
                "<a href='notes.txt'>notes.txt</a></body></html>",
    "/backup/notes.txt": "TODO: remove this folder before going live\n",
}

class Site(BaseHTTPRequestHandler):
    def reply(self, code, text, extra=()):
        body = text.encode()
        self.send_response(code)
        kind = "text/plain" if self.path.endswith(".txt") else "text/html"
        self.send_header("Content-Type", kind + "; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        for name, value in extra:
            self.send_header(name, value)
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(body)

    def do_GET(self):
        path = self.path.split("?")[0]
        if path == "/admin":
            self.reply(403, "<h1>403 Forbidden</h1>")
        elif path == "/backup":
            self.reply(301, "", [("Location", "/backup/")])
        elif path in PAGES:
            self.reply(200, PAGES[path], [("Set-Cookie", "session=lab123")] if path == "/login" else [])
        else:
            self.reply(404, "<h1>404 Not Found</h1>")

    do_HEAD = do_GET

    def do_POST(self):
        size = min(int(self.headers.get("Content-Length", 0)), 4096)
        data = parse_qs(self.rfile.read(size).decode(errors="replace"))
        user, password = data.get("username", [""])[0], data.get("password", [""])[0]
        if self.path == "/login" and USERS.get(user) == password and user:
            self.reply(200, "<h1>Welcome " + user.title() + "</h1>")
        else:
            self.reply(200, FORM.format(msg="<p>Login failed</p>"))

    def log_message(self, *args):
        pass

if __name__ == "__main__":
    print("Open http://127.0.0.1:8080/")
    ThreadingHTTPServer(("127.0.0.1", 8080), Site).serve_forever()
EOF_LAB

# ---------- exercise ----------
need msfconsole metasploit-framework
T="${1:-127.0.0.1}"; P="${2:-8080}"; lab_only "$T"
[[ "$P" =~ ^[0-9]+$ ]] || die "Bad port: $P"
[ "$T:$P" = 127.0.0.1:8080 ] && start_site
note "Scanner module only: it reads a banner and exploits nothing. Starting takes a while."
show msfconsole -q -n -x "use auxiliary/scanner/http/http_version; set RHOSTS $T; set RPORT $P; run; exit"
note "Continue the Metasploitable 2 exercise by hand from chapter 24."
