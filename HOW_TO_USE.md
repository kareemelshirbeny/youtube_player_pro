# كيفية الاستخدام - دليل شامل / Complete Usage Guide

## 🎯 نظرة عامة / Overview

هذا الـ package يحل مشكلة عرض فيديوهات YouTube في وضع ملء الشاشة بشكل صحيح.

This package solves the problem of displaying YouTube videos in fullscreen mode correctly.

---

## 📱 التطبيق التجريبي جاهز! / Demo App is Ready!

المشروع يحتوي على تطبيق تجريبي كامل يمكنك تشغيله مباشرة:

```bash
flutter run
```

سترى:

- ✅ مشغل YouTube يعمل
- ✅ قائمة فيديوهات جاهزة
- ✅ أزرار تحكم (Play, Pause, Stop, Seek)
- ✅ إمكانية تحميل فيديو من URL
- ✅ وضع ملء الشاشة يعمل بشكل صحيح

---

## 🚀 استخدامه في مشروعك الخاص / Use in Your Own Project

### الخطوة 1: نسخ الملفات / Copy Files

انسخ هذه المجلدات إلى مشروعك:

```
نسخ من youtube_player إلى مشروعك:
├── lib/src/                    # كل المجلد
├── lib/youtube_player.dart     # الملف الرئيسي
```

### الخطوة 2: إضافة المكتبات / Add Dependencies

في `pubspec.yaml`:

```yaml
dependencies:
  webview_flutter: ^4.10.0
  webview_flutter_android: ^4.0.0
  webview_flutter_wkwebview: ^3.16.0
```

```bash
flutter pub get
```

### الخطوة 3: إعداد Android

في `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
    ...
</manifest>
```

### الخطوة 4: إعداد iOS

في `ios/Runner/Info.plist`:

```xml
<dict>
    ...
    <key>io.flutter.embedded_views_preview</key>
    <true/>
    <key>NSAppTransportSecurity</key>
    <dict>
        <key>NSAllowsArbitraryLoads</key>
        <true/>
    </dict>
</dict>
```

### الخطوة 5: استخدم في الكود / Use in Code

```dart
import 'package:flutter/material.dart';
import 'package:youtube_player/youtube_player.dart';

class MyVideoPage extends StatefulWidget {
  @override
  _MyVideoPageState createState() => _MyVideoPageState();
}

class _MyVideoPageState extends State<MyVideoPage> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      videoId: 'dQw4w9WgXcQ', // ضع Video ID هنا
      autoPlay: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('My Video')),
      body: Column(
        children: [
          // المشغل
          YoutubePlayer(
            controller: _controller,
            enableFullscreen: true, // مهم لملء الشاشة!
          ),

          // أزرار التحكم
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
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose(); // مهم جداً!
    super.dispose();
  }
}
```

---

## 🎬 أمثلة عملية / Practical Examples

### مثال 1: تشغيل فيديو واحد / Play Single Video

```dart
class SingleVideoPlayer extends StatefulWidget {
  final String videoId;

  const SingleVideoPlayer({Key? key, required this.videoId}) : super(key: key);

  @override
  _SingleVideoPlayerState createState() => _SingleVideoPlayerState();
}

class _SingleVideoPlayerState extends State<SingleVideoPlayer> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      videoId: widget.videoId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: YoutubePlayer(controller: _controller),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
```

### مثال 2: قائمة فيديوهات / Video List

```dart
class VideoListPage extends StatelessWidget {
  final videos = [
    {'id': 'dQw4w9WgXcQ', 'title': 'Video 1'},
    {'id': 'jNQXAC9IVRw', 'title': 'Video 2'},
    {'id': 'kJQP7kiw5Fk', 'title': 'Video 3'},
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: videos.length,
      itemBuilder: (context, index) {
        final video = videos[index];
        return ListTile(
          leading: Image.network(
            YoutubeHelper.getThumbnailUrl(video['id']!),
            width: 100,
            height: 75,
            fit: BoxFit.cover,
          ),
          title: Text(video['title']!),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SingleVideoPlayer(
                  videoId: video['id']!,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
```

### مثال 3: تحميل من URL / Load from URL

```dart
class UrlVideoPlayer extends StatefulWidget {
  @override
  _UrlVideoPlayerState createState() => _UrlVideoPlayerState();
}

class _UrlVideoPlayerState extends State<UrlVideoPlayer> {
  late YoutubePlayerController _controller;
  final _urlController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(videoId: '');
  }

  void _loadVideo() {
    final videoId = YoutubeHelper.extractVideoId(_urlController.text);
    if (videoId != null) {
      _controller.loadVideoById(videoId);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid YouTube URL')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Load from URL')),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _urlController,
                    decoration: InputDecoration(
                      hintText: 'Paste YouTube URL here',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _loadVideo,
                  child: Text('Load'),
                ),
              ],
            ),
          ),
          Expanded(
            child: YoutubePlayer(controller: _controller),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _urlController.dispose();
    super.dispose();
  }
}
```

### مثال 4: مشغل مع تحكم كامل / Full Control Player

```dart
class FullControlPlayer extends StatefulWidget {
  @override
  _FullControlPlayerState createState() => _FullControlPlayerState();
}

class _FullControlPlayerState extends State<FullControlPlayer> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(videoId: 'dQw4w9WgXcQ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Full Control')),
      body: Column(
        children: [
          YoutubePlayer(controller: _controller),

          // عرض الحالة
          ValueListenableBuilder(
            valueListenable: _controller,
            builder: (context, value, child) {
              return Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text('State: ${value.playerState.name}'),
                    Text('Position: ${value.position.inSeconds}s'),
                    Text('Duration: ${value.duration.inSeconds}s'),
                    LinearProgressIndicator(
                      value: value.duration.inSeconds > 0
                          ? value.position.inSeconds / value.duration.inSeconds
                          : 0,
                    ),
                  ],
                ),
              );
            },
          ),

          // أزرار التحكم
          Wrap(
            spacing: 8,
            children: [
              ElevatedButton.icon(
                icon: Icon(Icons.play_arrow),
                label: Text('Play'),
                onPressed: () => _controller.play(),
              ),
              ElevatedButton.icon(
                icon: Icon(Icons.pause),
                label: Text('Pause'),
                onPressed: () => _controller.pause(),
              ),
              ElevatedButton.icon(
                icon: Icon(Icons.stop),
                label: Text('Stop'),
                onPressed: () => _controller.stop(),
              ),
              ElevatedButton.icon(
                icon: Icon(Icons.replay_10),
                label: Text('-10s'),
                onPressed: () {
                  final newPos = _controller.value.position - Duration(seconds: 10);
                  _controller.seekTo(newPos.isNegative ? Duration.zero : newPos);
                },
              ),
              ElevatedButton.icon(
                icon: Icon(Icons.forward_10),
                label: Text('+10s'),
                onPressed: () {
                  _controller.seekTo(
                    _controller.value.position + Duration(seconds: 10),
                  );
                },
              ),
            ],
          ),
        ],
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

---

## 🔥 نصائح مهمة / Important Tips

### ✅ افعل / Do

1. **استخدم late للمتحكم**

```dart
late YoutubePlayerController _controller;
```

2. **استدعِ dispose دائماً**

```dart
@override
void dispose() {
  _controller.dispose();
  super.dispose();
}
```

3. **تحقق من Video ID**

```dart
String? videoId = YoutubeHelper.extractVideoId(url);
if (videoId != null && YoutubeHelper.isValidVideoId(videoId)) {
  // استخدم الـ ID
}
```

4. **استخدم ValueListenableBuilder للحالة**

```dart
ValueListenableBuilder(
  valueListenable: _controller,
  builder: (context, value, child) {
    // استخدم value.isPlaying, value.position, etc.
  },
)
```

### ❌ لا تفعل / Don't

1. **لا تنسى dispose**

```dart
❌ // نسيان dispose يسبب memory leak
✅ _controller.dispose();
```

2. **لا تستخدم Video ID غير صحيح**

```dart
❌ YoutubePlayerController(videoId: 'invalid');
✅ YoutubePlayerController(videoId: 'dQw4w9WgXcQ'); // 11 characters
```

3. **لا تنسى الصلاحيات**

```dart
❌ // نسيان INTERNET permission
✅ // أضف في AndroidManifest.xml
```

---

## 🐛 حل المشاكل / Troubleshooting

### المشكلة: الفيديو لا يعمل

```dart
// تأكد من:
1. إضافة INTERNET permission
2. Video ID صحيح (11 حرف)
3. الاتصال بالإنترنت
4. انتظار isReady = true
```

### المشكلة: ملء الشاشة لا يعمل

```dart
// تأكد من:
1. enableFullscreen: true
2. إعدادات Info.plist صحيحة
3. إعدادات AndroidManifest.xml صحيحة
```

### المشكلة: الشاشة السوداء

```dart
// الحل:
ValueListenableBuilder(
  valueListenable: _controller,
  builder: (context, value, child) {
    if (!value.isReady) {
      return Center(child: CircularProgressIndicator());
    }
    return YoutubePlayer(controller: _controller);
  },
)
```

للمزيد اقرأ: [TROUBLESHOOTING.md](TROUBLESHOOTING.md)

---

## 📚 المزيد من الموارد / More Resources

- [README.md](README.md) - التوثيق الكامل
- [QUICKSTART.md](QUICKSTART.md) - البدء السريع
- [FEATURES.md](FEATURES.md) - قائمة المميزات
- [TROUBLESHOOTING.md](TROUBLESHOOTING.md) - حل المشاكل
- [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md) - ملخص المشروع
- [lib/main.dart](lib/main.dart) - التطبيق التجريبي
- [lib/src/examples/advanced_example.dart](lib/src/examples/advanced_example.dart) - مثال متقدم

---

## 🎉 خلاص! جاهز للاستخدام / That's It! Ready to Use

الآن لديك:

- ✅ YouTube player يعمل
- ✅ ملء الشاشة يعمل بشكل صحيح
- ✅ جميع أزرار التحكم
- ✅ أمثلة جاهزة
- ✅ توثيق كامل

**ابدأ الآن:**

```bash
flutter run
```

---

**💬 هل تحتاج مساعدة؟ / Need Help?**

1. راجع الأمثلة في `lib/main.dart`
2. اقرأ [TROUBLESHOOTING.md](TROUBLESHOOTING.md)
3. جرب [advanced_example.dart](lib/src/examples/advanced_example.dart)

**بالتوفيق! 🚀 Good Luck!**
