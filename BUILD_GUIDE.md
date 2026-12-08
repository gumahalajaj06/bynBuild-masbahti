# دليل البناء

## المتطلبات
- Flutter **3.27.4** (مثبّت في الـ workflows) — يدعم Android 5+ و iOS 12+. الإصدارات الأحدث جداً قد ترفع الحد الأدنى للنظام؛ إن استخدمتها تحقّق من الحد الأدنى بعد `flutter create`.
- JDK 17، Android SDK. للـ iOS: macOS + Xcode 15+ + CocoaPods.

## الإعداد الأول
```bash
./tool/bootstrap.sh
git add -A && git commit -m "Initial project"
```
السكربت يشغّل `flutter create` (لتوليد gradle wrapper وملفات Xcode بما يناسب إصدار Flutter لديك)
ثم `tool/configure_native.py` الذي يضبط: applicationId، minSdk 21، targetSdk 35، ABI filters،
التوقيع عبر `android/key.properties`، R8/ProGuard، اسم التطبيق، أذونات Android،
iOS 12.0، Info.plist. السكربت idempotent.

> targetSdk: Google Play يرفع الحد المطلوب سنوياً. تحقّق من الرقم الحالي في Play Console وعدّل `TARGET_SDK` في السكربت إن لزم.

## التشغيل والاختبار
```bash
flutter run                              # جهاز/محاكي
flutter analyze
flutter test                             # unit + widget
flutter test integration_test            # على جهاز/محاكي متصل
```

## بناء Android محلياً
```bash
flutter build apk --release --target-platform android-arm,android-arm64 --split-per-abi
flutter build appbundle --release --target-platform android-arm,android-arm64
```
بدون `android/key.properties` سيُوقَّع البناء بمفتاح debug (للتجربة فقط، غير صالح للنشر).

## بناء iOS محلياً
```bash
cd ios && pod install && cd ..
flutter build ipa --release        # يتطلب حساب Apple Developer وتوقيعاً صحيحاً في Xcode
```

## الخطوط (10 خطوط عربية من Google Fonts)
```bash
python3 tool/download_fonts.py   # يحمّلها إلى assets/fonts ويكتب قسم fonts في pubspec.yaml
flutter pub get
```
الخطوط: Cairo, Tajawal, Almarai, Amiri, Noto Kufi Arabic, Noto Naskh Arabic, IBM Plex Sans Arabic, El Messiri, Changa, Readex Pro
(ترخيص OFL). تغيّر من **الإعدادات ← الخط**. `bootstrap.sh` والـ workflows يشغّلانه تلقائياً؛ إن كنت بلا إنترنت يعمل التطبيق بخط النظام.
اعمل commit للخطوط بعد تحميلها.

## ملاحظة ABI
لا نضع `abiFilters` في gradle لأنه يتعارض مع `--split-per-abi`؛ اختيار arm64 وarmeabi-v7a يتم بـ `--target-platform android-arm,android-arm64` (موجود في الأوامر والـ workflows).
