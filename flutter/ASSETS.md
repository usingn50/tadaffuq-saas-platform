# أصول ثنائية غير مرفوعة في هذا المستودع

كود تطبيق Flutter في هذا المجلد هو نسخة v2 بهوية Figma. الملفات الثنائية التالية موجودة في النسخة الأصلية المضغوطة لكنها ليست في هذا المستودع، ويجب استعادتها قبل تشغيل التطبيق:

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

ملف `android/gradle/wrapper/gradle-wrapper.jar` غير مرفوع. عند فتح المشروع في Android Studio أو تشغيل `flutter create` على المشروع يُستعاد ملف الـwrapper تلقائياً، أو يُنسخ من أي مشروع Flutter جديد بنفس البنية.

بدون الخطوط يعمل التطبيق بخط النظام الافتراضي، لكن الهوية البصرية المقصودة تحتاج استعادتها.
