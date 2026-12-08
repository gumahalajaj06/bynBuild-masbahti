# مِسبحتي | Masbahati

تطبيق مسبحة رقمية بـ Flutter لنظامي Android وiOS (`com.gumah.masbaha`) — المطوّر: Gumah Alajaj.

## الميزات
- واجهة تكيّفية: Material 3 مخصّص على Android، و Cupertino حقيقي على iPhone/iPad
  (`CupertinoTabScaffold`, `CupertinoNavigationBar`, `CupertinoActionSheet`, `CupertinoAlertDialog`,
  `CupertinoSwitch`, `CupertinoSlidingSegmentedControl`).
- مسبحة تفاعلية مرسومة بـ `CustomPainter` (33 خرزة، فواصل ذهبية، شرابة، تعليقة «الله»، خلفية مسجد وفوانيس).
- محرك تسبيح مستقل (`domain/usecases/tasbeeh_engine.dart`): عدّاد، أهداف، دورات، انتقال تلقائي بين الأذكار.
- SQLite (`sqflite`) لحفظ الجلسة والإحصائيات اليومية والإعدادات؛ لا تضيع البيانات عند إغلاق التطبيق.
- Riverpod لإدارة الحالة، عربي/إنجليزي + RTL، وضع فاتح/داكن، اهتزاز وصوت نقر اختياريان.
- لا إنترنت، لا تحليلات، لا إعلانات، وإذن واحد فقط: `VIBRATE`.

## الأجهزة المدعومة
- Android 5.0+ (minSdk 21)، مع ABIs: `arm64-v8a` (الأجهزة الحديثة) و `armeabi-v7a` (الأجهزة القديمة 32-bit).
- iOS 12.0+ (iPhone وiPad).

## البدء السريع
```bash
./tool/bootstrap.sh      # ينشئ android/ و ios/ ويطبّق الإعدادات (مرة واحدة)
flutter run
flutter test
```
ثم اقرأ `BUILD_GUIDE.md` و `RELEASE_GUIDE.md`.

## هيكل المشروع
`lib/core` (ثوابت، ثيم، منصّة) · `lib/domain` (كيانات، محرك، واجهات) · `lib/data` (SQLite) ·
`lib/presentation` (شاشات، ويدجت، متحكمات) · `tool/` (سكربتات) · `.github/workflows` (CI/CD).
