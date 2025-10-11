# البدء السريع / Quick Start Guide

## 🚀 تثبيت في 3 خطوات / Install in 3 Steps

### الخطوة 1: أضف المكتبات / Step 1: Add Dependencies

أضف في `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  webview_flutter: ^4.10.0
  webview_flutter_android: ^4.0.0
  webview_flutter_wkwebview: ^3.16.0
```

ثم شغل:

```bash
flutter pub get
```

### الخطوة 2: إعداد المنصات / Step 2: Platform Setup

#### Android

افتح `android/app/src/main/AndroidManifest.xml` وأضف:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- أضف هذه الأسطر -->
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />

    <application ...>
        ...
    </application>
</manifest>
```

#### iOS

افتح `ios/Runner/Info.plist` وأضف:

```xml
<dict>
    ...
    <!-- أضف هذه الأسطر -->
    <key>io.flutter.embedded_views_preview</key>
    <true/>
    <key>NSAppTransportSecurity</key>
    <dict>
        <key>NSAllowsArbitraryLoads</key>
        <true/>
    </dict>
</dict>
```

### الخطوة 3: استخدم المشغل / Step 3: Use the Player

انسخ ملفات الـ package:

- `lib/src/` كاملاً
- `lib/youtube_player.dart`

## 📱 أول تطبيق / Your First App

```dart
import 'package:flutter/material.dart';
import 'package:youtube_player/youtube_player.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: VideoPlayerPage(),
    );
  }
}

class VideoPlayerPage extends StatefulWidget {
  @override
  _VideoPlayerPageState createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      videoId: 'dQw4w9WgXcQ',
      autoPlay: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('YouTube Player')),
      body: YoutubePlayer(
        controller: _controller,
        enableFullscreen: true,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
```

## ✅ جاهز! / That's It!

شغل التطبيق:

```bash
flutter run
```

## 🎯 الخطوات التالية / Next Steps

### 1. أضف أزرار تحكم / Add Controls

```dart
Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    IconButton(
      icon: Icon(Icons.play_arrow),
      onPressed: () => _controller.play(),
    ),
    IconButton(
      icon: Icon(Icons.pause),
      onPressed: () => _controller.pause(),
    ),
    IconButton(
      icon: Icon(Icons.stop),
      onPressed: () => _controller.stop(),
    ),
  ],
)
```

### 2. اعرض حالة المشغل / Show Player State

```dart
ValueListenableBuilder(
  valueListenable: _controller,
  builder: (context, value, child) {
    return Text(
      'Status: ${value.playerState.name}\n'
      'Position: ${value.position.inSeconds}s\n'
      'Duration: ${value.duration.inSeconds}s',
    );
  },
)
```

### 3. حمّل فيديو من رابط / Load Video from URL

```dart
TextEditingController _urlController = TextEditingController();

TextField(
  controller: _urlController,
  decoration: InputDecoration(hintText: 'Enter YouTube URL'),
)

ElevatedButton(
  onPressed: () {
    String? videoId = YoutubeHelper.extractVideoId(
      _urlController.text,
    );
    if (videoId != null) {
      _controller.loadVideoById(videoId);
    }
  },
  child: Text('Load Video'),
)
```

## 🎨 أمثلة جاهزة / Ready Examples

المشروع يحتوي على أمثلة جاهزة:

1. **Basic Example** - في `lib/main.dart`

   - مشغل بسيط مع أزرار تحكم
   - قائمة فيديوهات جاهزة
   - تحميل فيديو من URL

2. **Advanced Example** - في `lib/src/examples/advanced_example.dart`
   - جميع المميزات
   - تحكم بالصوت
   - عرض الصور المصغرة
   - معلومات مفصلة

## 🔥 نصائح سريعة / Quick Tips

### ✅ افعل / Do

```dart
✅ استخدم late للمتحكم
✅ استدعِ dispose() دائماً
✅ تحقق من صحة Video ID
✅ استخدم ValueListenableBuilder للحالة
```

### ❌ لا تفعل / Don't

```dart
❌ لا تنسى dispose()
❌ لا تستخدم Video ID غير صحيح
❌ لا تعيد بناء كل الواجهة عند تغيير الحالة
❌ لا تنسى إضافة صلاحيات الإنترنت
```

## 🐛 مشاكل شائعة / Common Issues

### 1. الفيديو لا يظهر

- ✅ تأكد من إضافة صلاحيات الإنترنت
- ✅ تحقق من صحة Video ID
- ✅ تأكد من الاتصال بالإنترنت

### 2. ملء الشاشة لا يعمل

- ✅ تأكد من `enableFullscreen: true`
- ✅ أضف إعدادات الدوران في Info.plist

### 3. الشاشة السوداء

- ✅ انتظر حتى `isReady = true`
- ✅ أضف loading widget

للمزيد اقرأ [TROUBLESHOOTING.md](TROUBLESHOOTING.md)

## 📚 وثائق إضافية / Additional Docs

- [README.md](README.md) - معلومات عامة
- [FEATURES.md](FEATURES.md) - قائمة المميزات الكاملة
- [TROUBLESHOOTING.md](TROUBLESHOOTING.md) - حل المشاكل
- [CHANGELOG.md](CHANGELOG.md) - سجل التحديثات

## 💡 هل تحتاج مساعدة؟ / Need Help?

1. اقرأ الوثائق أولاً 📖
2. جرب الأمثلة الجاهزة 🧪
3. افتح issue على GitHub 🐛

---

**تهانينا! 🎉 أنت الآن جاهز لاستخدام YouTube Player!**

**Congratulations! 🎉 You're now ready to use YouTube Player!**
