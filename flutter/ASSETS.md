# أصول Flutter الثنائية

كود تطبيق Flutter في هذا المجلد هو نسخة v2 بهوية Figma. تمت استعادة الملفات الثنائية التالية إلى مجلد المشروع لتشغيل النسخة المقصودة:

## الخطوط

في `assets/fonts/`، ثلاثة أوزان لكل خط، مربوطة في `pubspec.yaml` وفي الثيم فاتحاً وداكناً:

- `Almarai-Regular.ttf`
- `Almarai-Bold.ttf`
- `Almarai-ExtraBold.ttf`
- `Tajawal-Regular.ttf`
- `Tajawal-Medium.ttf`
- `Tajawal-Bold.ttf`

الخطان مفتوحا المصدر برخصة SIL Open Font License، ونصا الرخصة مرفوعان هنا: `assets/fonts/Almarai-OFL.txt` و`assets/fonts/Tajawal-OFL.txt`. يمكن تنزيل الخطين من Google Fonts (Almarai وTajawal) ووضع ملفات `.ttf` بالأسماء نفسها في `assets/fonts/`.

## Gradle wrapper

ملف `android/gradle/wrapper/gradle-wrapper.jar` مرفق الآن مع المشروع. إذا أُعيد إنشاء نسخة نظيفة من المشروع، يجب الحفاظ عليه أو استعادته قبل البناء.

ملفات الخطوط مرفقة مع نصوص رخصة SIL OFL. إذا أُعيد إنشاء نسخة نظيفة من المشروع، يجب الحفاظ على هذه الملفات أو استعادتها قبل البناء.
