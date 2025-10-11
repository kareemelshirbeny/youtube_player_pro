# دليل حل المشاكل / Troubleshooting Guide

## المشاكل الشائعة / Common Issues

### 1. الفيديو لا يعمل / Video Not Playing

#### المشكلة / Problem

الفيديو لا يظهر أو لا يشتغل

#### الحلول / Solutions

**أ) تأكد من صلاحيات الإنترنت / Check Internet Permissions**

Android (`android/app/src/main/AndroidManifest.xml`):

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

iOS (`ios/Runner/Info.plist`):

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

**ب) تأكد من صحة Video ID / Verify Video ID**

```dart
// استخدم YoutubeHelper للتأكد من صحة Video ID
String? videoId = YoutubeHelper.extractVideoId(yourUrl);
bool isValid = YoutubeHelper.isValidVideoId(videoId);
```

### 2. ملء الشاشة لا يعمل / Fullscreen Not Working

#### المشكلة / Problem

عند الضغط على زر ملء الشاشة لا يحدث شيء

#### الحلول / Solutions

**أ) تأكد من enableFullscreen**

```dart
YoutubePlayer(
  controller: _controller,
  enableFullscreen: true, // تأكد أنه true
)
```

**ب) تأكد من إعدادات الدوران / Check Rotation Settings**

iOS (`ios/Runner/Info.plist`):

```xml
<key>UISupportedInterfaceOrientations</key>
<array>
    <string>UIInterfaceOrientationPortrait</string>
    <string>UIInterfaceOrientationLandscapeLeft</string>
    <string>UIInterfaceOrientationLandscapeRight</string>
</array>
```

### 3. الشاشة السوداء / Black Screen

#### المشكلة / Problem

الشاشة تظهر سوداء بدون فيديو

#### الحلول / Solutions

**أ) تأكد من تهيئة WebView / Initialize WebView Properly**

```dart
// في initState
@override
void initState() {
  super.initState();
  _controller = YoutubePlayerController(
    videoId: 'YOUR_VIDEO_ID',
    autoPlay: false,
  );
}
```

**ب) أضف loading widget**

```dart
YoutubePlayer(
  controller: _controller,
  loadingWidget: Center(
    child: CircularProgressIndicator(),
  ),
)
```

### 4. الخطأ: Invalid Video ID

#### المشكلة / Problem

تظهر رسالة خطأ تقول Invalid Video ID

#### الحلول / Solutions

**أ) تحقق من طول Video ID**

- Video ID يجب أن يكون 11 حرف بالضبط
- مثال صحيح: `dQw4w9WgXcQ`

**ب) استخدم YoutubeHelper لاستخراج ID من الرابط**

```dart
String url = 'https://www.youtube.com/watch?v=dQw4w9WgXcQ';
String? videoId = YoutubeHelper.extractVideoId(url);
```

### 5. الفيديو يتقطع أو بطيء / Video Stuttering

#### المشكلة / Problem

الفيديو يتقطع أثناء التشغيل

#### الحلول / Solutions

**أ) تحقق من سرعة الإنترنت**

- تأكد من وجود اتصال إنترنت جيد

**ب) تحقق من حالة التحميل / Check Buffering State**

```dart
ValueListenableBuilder(
  valueListenable: _controller,
  builder: (context, value, child) {
    if (value.isBuffering) {
      return Center(child: CircularProgressIndicator());
    }
    return SomeWidget();
  },
)
```

### 6. لا يعمل على iOS / Not Working on iOS

#### المشكلة / Problem

الفيديو يعمل على Android ولكن لا يعمل على iOS

#### الحلول / Solutions

**أ) أضف embedded views في Info.plist**

```xml
<key>io.flutter.embedded_views_preview</key>
<true/>
```

**ب) أضف NSAppTransportSecurity**

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

### 7. Player Controls لا تعمل / Player Controls Not Working

#### المشكلة / Problem

أزرار التحكم (Play, Pause) لا تستجيب

#### الحلول / Solutions

**أ) انتظر حتى يكون Player جاهز**

```dart
ValueListenableBuilder(
  valueListenable: _controller,
  builder: (context, value, child) {
    return ElevatedButton(
      onPressed: value.isReady ? () => _controller.play() : null,
      child: Text('Play'),
    );
  },
)
```

**ب) تحقق من JavaScript**

```dart
YoutubePlayerController(
  videoId: 'YOUR_VIDEO_ID',
  showControls: true, // تأكد من تفعيل الكونترولز
)
```

### 8. Memory Leak

#### المشكلة / Problem

التطبيق يستهلك الكثير من الذاكرة

#### الحلول / Solutions

**أ) تأكد من استدعاء dispose**

```dart
@override
void dispose() {
  _controller.dispose(); // مهم جداً!
  super.dispose();
}
```

## أفضل الممارسات / Best Practices

### 1. التهيئة الصحيحة / Proper Initialization

```dart
late YoutubePlayerController _controller;

@override
void initState() {
  super.initState();
  _controller = YoutubePlayerController(
    videoId: 'YOUR_VIDEO_ID',
    autoPlay: false,
  );
}

@override
void dispose() {
  _controller.dispose();
  super.dispose();
}
```

### 2. معالجة الأخطاء / Error Handling

```dart
YoutubePlayer(
  controller: _controller,
  errorWidget: (error) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.error, color: Colors.red, size: 48),
        SizedBox(height: 16),
        Text('Error: $error'),
        ElevatedButton(
          onPressed: () => _controller.reload(),
          child: Text('Retry'),
        ),
      ],
    ),
  ),
)
```

### 3. استخدام Loading State

```dart
ValueListenableBuilder(
  valueListenable: _controller,
  builder: (context, value, child) {
    if (!value.isReady) {
      return Center(child: CircularProgressIndicator());
    }
    return YourContent();
  },
)
```

## الحصول على المساعدة / Getting Help

إذا واجهت مشكلة غير مذكورة هنا:

1. تأكد من استخدام أحدث إصدار من المكتبة
2. راجع الأمثلة في المشروع
3. افتح issue على GitHub مع:
   - وصف المشكلة
   - كود يوضح المشكلة
   - Platform (Android/iOS)
   - نسخة Flutter
   - أي error messages

## معلومات مفيدة / Useful Information

### Supported Video ID Formats

- Direct ID: `dQw4w9WgXcQ`
- Watch URL: `https://www.youtube.com/watch?v=dQw4w9WgXcQ`
- Short URL: `https://youtu.be/dQw4w9WgXcQ`
- Embed URL: `https://www.youtube.com/embed/dQw4w9WgXcQ`

### Player States

- `unstarted`: لم يبدأ بعد
- `ended`: انتهى الفيديو
- `playing`: قيد التشغيل
- `paused`: متوقف مؤقتاً
- `buffering`: يحمل البيانات
- `cued`: جاهز للتشغيل

### Minimum Requirements

- Flutter SDK: >= 3.9.2
- Android: minSdkVersion 21 (Android 5.0+)
- iOS: iOS 11.0+
