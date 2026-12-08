# دليل الإصدار

## 1) الإصدار
```bash
tool/bump_version.sh patch "وصف التغيير"   # يحدّث pubspec.yaml و CHANGELOG.md
git commit -am "Release x.y.z" && git tag vx.y.z && git push --follow-tags
```
دفع Tag يبدأ `android_release.yml` و `ios_release.yml`؛ ملفات APK/AAB تُرفق تلقائياً بـ GitHub Release.

## 2) أسرار GitHub لأندرويد (Settings → Secrets → Actions)
أنشئ Keystore مرة واحدة واحتفظ بنسخة آمنة (فقدانه = عدم القدرة على تحديث التطبيق):
```bash
keytool -genkey -v -keystore masbaha-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias masbaha
base64 -w0 masbaha-release.jks    # الصق الناتج في ANDROID_KEYSTORE_BASE64
```
الأسرار: `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD`, `ANDROID_KEY_ALIAS`.
يُنصح بتفعيل Play App Signing عند رفع الـ AAB.

## 3) أسرار iOS
يتطلب حساب Apple Developer مدفوعاً:
- `IOS_DIST_CERT_P12_BASE64` / `IOS_DIST_CERT_PASSWORD`: شهادة Apple Distribution بصيغة p12.
- `IOS_PROVISIONING_PROFILE_BASE64`: ملف App Store Provisioning لـ `com.gumah.masbaha`.
- `APPLE_TEAM_ID`.
- (اختياري لـ TestFlight) `APPSTORE_API_KEY_ID`, `APPSTORE_API_ISSUER_ID`, `APPSTORE_API_PRIVATE_KEY`.

إن غابت الأسرار يفشل الـ workflow برسالة واضحة ولا يُنتج IPA وهمياً.

## 4) النشر
- Google Play: ارفع `masbahati-*.aab` ومعه سياسة الخصوصية المنشورة على رابط عام.
- App Store: يُرفع الـ IPA إلى TestFlight ثم يُرسل للمراجعة من App Store Connect.
