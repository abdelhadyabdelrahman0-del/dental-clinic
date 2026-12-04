# تشغيل التطبيق كموبايل أبلكيشن

1. `flutter create --org com.clinic --project-name clinic_app .`   (داخل فولدر فاضي)
2. انسخ `lib/` و `pubspec.yaml` من هنا فوق اللي اتعمل.
3. `flutter pub get`

## أندرويد
- `android/app/build.gradle(.kts)`: خلي `minSdk = 21` على الأقل.
- مفيش صلاحيات إضافية لازمة لـ image_picker في أندرويد الحديث.

## iOS
ضيف في `ios/Runner/Info.plist` جوه `<dict>`:

```xml
<key>NSCameraUsageDescription</key>
<string>نحتاج الكاميرا لتصوير الأسنان وإرسال الحالة للدكتور</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>نحتاج الوصول للمعرض لاختيار صورة السن</string>
```

## تشغيل وبناء
- `flutter run`
- أندرويد: `flutter build apk --release`
- iOS: `flutter build ipa` (محتاج Mac)
