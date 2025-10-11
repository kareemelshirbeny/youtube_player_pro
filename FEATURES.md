# مميزات YouTube Player Package / Features

## 🎯 المميزات الأساسية / Core Features

### 1. تشغيل الفيديوهات / Video Playback

- ✅ تشغيل فيديوهات YouTube باستخدام iFrame API
- ✅ دعم جميع صيغ روابط YouTube
- ✅ تشغيل تلقائي اختياري
- ✅ بدء التشغيل من نقطة محددة

```dart
YoutubePlayerController(
  videoId: 'dQw4w9WgXcQ',
  autoPlay: true,
  startSeconds: 30, // يبدأ من الثانية 30
)
```

### 2. وضع ملء الشاشة / Fullscreen Mode

- ✅ دعم كامل لوضع ملء الشاشة
- ✅ دوران تلقائي للشاشة (Landscape)
- ✅ إخفاء Status bar في وضع ملء الشاشة
- ✅ أزرار تحكم مخصصة
- ✅ الخروج السهل من وضع ملء الشاشة

```dart
YoutubePlayer(
  controller: controller,
  enableFullscreen: true, // تفعيل ملء الشاشة
)
```

### 3. التحكم الكامل بالتشغيل / Complete Playback Control

#### Play / Pause / Stop

```dart
_controller.play();    // تشغيل
_controller.pause();   // إيقاف مؤقت
_controller.stop();    // إيقاف نهائي
```

#### Seek / التقديم والإرجاع

```dart
// الانتقال إلى ثانية محددة
_controller.seekTo(Duration(seconds: 60));

// التقديم 10 ثواني
_controller.seekTo(
  _controller.value.position + Duration(seconds: 10)
);

// الإرجاع 10 ثواني
_controller.seekTo(
  _controller.value.position - Duration(seconds: 10)
);
```

#### Volume Control / التحكم بالصوت

```dart
// رفع الصوت إلى 80%
_controller.setVolume(80);

// كتم الصوت
_controller.muteVideo();

// إلغاء كتم الصوت
_controller.unMuteVideo();
```

### 4. استخراج Video ID / Video ID Extraction

يدعم جميع صيغ روابط YouTube:

```dart
// Standard URL
YoutubeHelper.extractVideoId(
  'https://www.youtube.com/watch?v=dQw4w9WgXcQ'
); // -> dQw4w9WgXcQ

// Short URL
YoutubeHelper.extractVideoId(
  'https://youtu.be/dQw4w9WgXcQ'
); // -> dQw4w9WgXcQ

// Embed URL
YoutubeHelper.extractVideoId(
  'https://www.youtube.com/embed/dQw4w9WgXcQ'
); // -> dQw4w9WgXcQ

// Direct ID
YoutubeHelper.extractVideoId('dQw4w9WgXcQ'); // -> dQw4w9WgXcQ
```

### 5. الصور المصغرة / Thumbnails

احصل على صور مصغرة بجودات مختلفة:

```dart
// Low quality (120x90)
YoutubeHelper.getThumbnailUrl(
  'dQw4w9WgXcQ',
  quality: ThumbnailQuality.low,
);

// Medium quality (320x180)
YoutubeHelper.getThumbnailUrl(
  'dQw4w9WgXcQ',
  quality: ThumbnailQuality.medium,
);

// High quality (480x360)
YoutubeHelper.getThumbnailUrl(
  'dQw4w9WgXcQ',
  quality: ThumbnailQuality.high,
);

// Max quality (1280x720)
YoutubeHelper.getThumbnailUrl(
  'dQw4w9WgXcQ',
  quality: ThumbnailQuality.max,
);
```

### 6. إدارة الحالة / State Management

تتبع حالة المشغل في الوقت الفعلي:

```dart
ValueListenableBuilder(
  valueListenable: controller,
  builder: (context, value, child) {
    return Column(
      children: [
        // حالة التشغيل
        Text('Playing: ${value.isPlaying}'),

        // موضع التشغيل
        Text('Position: ${value.position}'),

        // مدة الفيديو
        Text('Duration: ${value.duration}'),

        // حالة المشغل
        Text('State: ${value.playerState.name}'),

        // التحميل
        Text('Buffering: ${value.isBuffering}'),

        // ملء الشاشة
        Text('Fullscreen: ${value.isFullscreen}'),

        // الجاهزية
        Text('Ready: ${value.isReady}'),
      ],
    );
  },
)
```

## 🎨 التخصيص / Customization

### 1. نسبة العرض للارتفاع / Aspect Ratio

```dart
YoutubePlayer(
  controller: controller,
  aspectRatio: 16 / 9,  // الافتراضي
  // aspectRatio: 4 / 3,   // 4:3
  // aspectRatio: 21 / 9,  // سينمائي
)
```

### 2. Loading Widget

```dart
YoutubePlayer(
  controller: controller,
  loadingWidget: Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircularProgressIndicator(),
        SizedBox(height: 16),
        Text('Loading video...'),
      ],
    ),
  ),
)
```

### 3. Error Widget

```dart
YoutubePlayer(
  controller: controller,
  errorWidget: (error) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.error, size: 48, color: Colors.red),
        SizedBox(height: 16),
        Text('Error: $error'),
        ElevatedButton(
          onPressed: () => controller.reload(),
          child: Text('Retry'),
        ),
      ],
    ),
  ),
)
```

### 4. Background Color

```dart
YoutubePlayer(
  controller: controller,
  backgroundColor: Colors.black, // أو أي لون آخر
)
```

## 📊 حالات المشغل / Player States

### PlayerState Enum

```dart
enum PlayerState {
  unstarted,   // لم يبدأ - الفيديو لم يبدأ التشغيل بعد
  ended,       // انتهى - الفيديو انتهى
  playing,     // يشغل - الفيديو قيد التشغيل
  paused,      // متوقف مؤقتاً - التشغيل متوقف مؤقتاً
  buffering,   // يحمل - يحمل البيانات
  cued,        // جاهز - جاهز للتشغيل
}
```

### استخدام الحالات / Using States

```dart
ValueListenableBuilder(
  valueListenable: controller,
  builder: (context, value, child) {
    switch (value.playerState) {
      case PlayerState.unstarted:
        return Text('Press play to start');
      case PlayerState.playing:
        return Icon(Icons.pause);
      case PlayerState.paused:
        return Icon(Icons.play_arrow);
      case PlayerState.ended:
        return Text('Video ended');
      case PlayerState.buffering:
        return CircularProgressIndicator();
      default:
        return Container();
    }
  },
)
```

## 🔧 الدوال المتقدمة / Advanced Functions

### 1. تحميل فيديو جديد / Load New Video

```dart
// تحميل فيديو جديد
await controller.loadVideoById('newVideoId');

// تحديث الصفحة
await controller.reload();
```

### 2. التحقق من صحة Video ID / Validate Video ID

```dart
bool isValid = YoutubeHelper.isValidVideoId('dQw4w9WgXcQ');
if (!isValid) {
  print('Invalid video ID');
}
```

### 3. معلومات الفيديو / Video Information

```dart
String videoId = controller.videoId;
String thumbnailUrl = YoutubeHelper.getThumbnailUrl(videoId);
```

## 🌐 دعم المنصات / Platform Support

| Platform | Status       | Notes              |
| -------- | ------------ | ------------------ |
| Android  | ✅ مدعوم     | يعمل بشكل كامل     |
| iOS      | ✅ مدعوم     | يعمل بشكل كامل     |
| Web      | ⚠️ محدود     | قد تحدث مشاكل CORS |
| Windows  | ❌ غير مدعوم | قيد التطوير        |
| macOS    | ❌ غير مدعوم | قيد التطوير        |
| Linux    | ❌ غير مدعوم | قيد التطوير        |

## 📱 الأداء / Performance

### نصائح للأداء الأفضل / Performance Tips

1. **تخلص من المتحكم / Dispose Controller**

```dart
@override
void dispose() {
  controller.dispose(); // مهم جداً!
  super.dispose();
}
```

2. **استخدم const حيثما أمكن / Use const**

```dart
const YoutubePlayer(
  // ... parameters
)
```

3. **تجنب إعادة بناء غير ضرورية / Avoid Unnecessary Rebuilds**

```dart
// استخدم ValueListenableBuilder فقط للأجزاء التي تتغير
ValueListenableBuilder(
  valueListenable: controller,
  builder: (context, value, child) {
    return SpecificWidget(value: value);
  },
)
```

## 🚀 أمثلة متقدمة / Advanced Examples

### 1. قائمة تشغيل / Playlist

```dart
class PlaylistPlayer extends StatefulWidget {
  final List<String> videoIds;

  const PlaylistPlayer({Key? key, required this.videoIds}) : super(key: key);

  @override
  State<PlaylistPlayer> createState() => _PlaylistPlayerState();
}

class _PlaylistPlayerState extends State<PlaylistPlayer> {
  late YoutubePlayerController _controller;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      videoId: widget.videoIds[0],
    );

    // استمع لحالة انتهاء الفيديو
    _controller.addListener(() {
      if (_controller.value.playerState == PlayerState.ended) {
        _playNext();
      }
    });
  }

  void _playNext() {
    if (_currentIndex < widget.videoIds.length - 1) {
      setState(() {
        _currentIndex++;
        _controller.loadVideoById(widget.videoIds[_currentIndex]);
      });
    }
  }

  void _playPrevious() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _controller.loadVideoById(widget.videoIds[_currentIndex]);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        YoutubePlayer(controller: _controller),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: Icon(Icons.skip_previous),
              onPressed: _currentIndex > 0 ? _playPrevious : null,
            ),
            IconButton(
              icon: Icon(Icons.skip_next),
              onPressed: _currentIndex < widget.videoIds.length - 1
                  ? _playNext
                  : null,
            ),
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
```

### 2. وضع Picture-in-Picture (Manual)

```dart
class PiPPlayer extends StatefulWidget {
  // ... implementation
}
```

## 📝 الملاحظات / Notes

1. يتطلب اتصال بالإنترنت / Requires internet connection
2. بعض الفيديوهات قد تكون محظورة من التضمين / Some videos may be restricted
3. استخدم HTTPS للروابط / Use HTTPS for links
4. تأكد من الصلاحيات في AndroidManifest.xml و Info.plist

## 🆘 الدعم / Support

- اقرأ [TROUBLESHOOTING.md](TROUBLESHOOTING.md) لحل المشاكل الشائعة
- راجع الأمثلة في المشروع
- افتح issue على GitHub للمساعدة
