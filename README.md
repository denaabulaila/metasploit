<div dir="rtl">

# Metasploit: سكربت تدريبي

**وحدة فحص تقرأ إصدار الخادم دون استغلال**

إعداد: **أ. دينا أبو ليلى** | Author: **Dena Abu Laila**

| الفصل في الكتاب | الموضوع | المستوى | يحتاج إلى |
|---|---|---|---|
| 24 | الاستغلال والهندسة الاجتماعية | متوسط | Kali Linux فقط |

## التنزيل والتشغيل

داخل Kali Linux:

</div>

```bash
curl -fsSLO https://raw.githubusercontent.com/denaabulaila/metasploit/main/metasploit.sh
bash metasploit.sh --install    # تثبيت الأداة، إن لم تكن مثبتة
bash metasploit.sh              # تشغيل التمرين
bash metasploit.sh --help       # المساعدة
```

<div dir="rtl">

يعرض `apt` حجم التنزيل ويطلب موافقتك قبل التثبيت.

مثال بخيارات:

</div>

```bash
bash metasploit.sh 192.168.56.102 80
```

<div dir="rtl">

## سؤال التجربة

ما الفرق بين auxiliary وexploit؟

## قبل أن تبدأ

- للتعلم على جهازك أو في مختبرك المعزول فقط. فحص أي جهاز أو موقع دون إذن مكتوب مخالف للقانون.
- يرفض السكربت أي هدف خارج `127.0.0.0/8` وشبكة المختبر `192.168.56.0/24`.
- الأداة نفسها من تطوير أصحابها ولها رخصتها. هذا المستودع يحتوي على سكربت التدريب فقط.

من سكربتات كتاب «دبلوم الاختراق الأخلاقي». [كل الأدوات](https://github.com/denaabulaila/ethical-hacking-diploma)

</div>
