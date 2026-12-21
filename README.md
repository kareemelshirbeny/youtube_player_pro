# YouTube Player Pro for Flutter

Play YouTube videos in Flutter with the official YouTube IFrame API: inline
or fullscreen, with a controller for play, pause, seek, volume and the
player's state.

[![pub package](https://img.shields.io/pub/v/youtube_player_pro.svg)](https://pub.dev/packages/youtube_player_pro)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

<div align="center">
  <a href="https://youtube.com/shorts/YAx3tXVHPmI">
    <img src="https://img.youtube.com/vi/YAx3tXVHPmI/maxresdefault.jpg" alt="YouTube Player Pro demo" width="600" />
  </a>
  <p><a href="https://youtube.com/shorts/YAx3tXVHPmI">Watch the demo on YouTube</a></p>
</div>

## Features

- Inline playback (no forced native fullscreen on iOS) and autoplay
- Fullscreen page in landscape that continues from the same second, then
  returns to the inline player where it stopped
- Controller: `play`, `pause`, `stop`, `seekTo`, `setVolume`, `muteVideo`,
  `loadVideoById`, `cueVideoById`, YouTube controls on/off
- Live state through `ValueListenableBuilder`: playing, buffering, position,
  duration, errors with readable messages
- `YoutubeHelper`: video ID from any YouTube link (watch, youtu.be, shorts,
  live, embed, mobile, music) and thumbnail URLs
- No Material dependency in the widgets: works in Material, Cupertino or
  plain `WidgetsApp` apps

## Platforms

| Android | iOS | macOS | Web | Windows | Linux |
| :-----: | :-: | :---: | :-: | :-----: | :---: |
|    ✅    |  ✅  |   ✅   |  ❌  |    ❌    |   ❌   |

The player runs in [webview_flutter](https://pub.dev/packages/webview_flutter),
which supports Android, iOS and macOS.

## Installation

```bash
flutter pub add youtube_player_pro
```

### Android

Release builds need internet access in `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

### iOS

Nothing to add.

### macOS

Allow outgoing connections in `macos/Runner/DebugProfile.entitlements` and
`macos/Runner/Release.entitlements`:

```xml
<key>com.apple.security.network.client</key>
<true/>
```

## Usage

```dart
import 'package:flutter/material.dart';
import 'package:youtube_player_pro/youtube_player_pro.dart';

class VideoPage extends StatefulWidget {
  const VideoPage({super.key});

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  final _controller = YoutubePlayerController(
    videoId: YoutubeHelper.extractVideoId('https://youtu.be/dQw4w9WgXcQ')!,
    autoPlay: true,
    mute: true, // browsers only autoplay muted videos everywhere
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Video')),
      body: Column(
        children: [
          YoutubePlayer(controller: _controller),
          ValueListenableBuilder<YoutubePlayerValue>(
            valueListenable: _controller,
            builder: (context, value, _) => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: Icon(value.isPlaying ? Icons.pause : Icons.play_arrow),
                  onPressed: value.isPlaying ? _controller.pause : _controller.play,
                ),
                Text('${value.position.inSeconds} / ${value.duration.inSeconds} s'),
                IconButton(
                  icon: const Icon(Icons.fullscreen),
                  onPressed: _controller.enterFullscreen,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

A complete app with a seek bar, volume, video switching and fullscreen is in
[example/lib/main.dart](example/lib/main.dart).

### Custom loading and error widgets

```dart
YoutubePlayer(
  controller: _controller,
  aspectRatio: 16 / 9,
  backgroundColor: Colors.black,
  loadingWidget: const Center(child: CircularProgressIndicator()),
  errorWidget: (message) => Center(child: Text(message)),
);
```

## API

### YoutubePlayerController

| Constructor argument | Default | Description                         |
| -------------------- | ------- | ----------------------------------- |
| `videoId`            | —       | YouTube video ID (11 characters)    |
| `autoPlay`           | `false` | Play as soon as the player is ready |
| `showControls`       | `true`  | Show YouTube's own controls         |
| `mute`               | `false` | Start muted                         |
| `startSeconds`       | `0`     | Start position in seconds           |
| `origin`             | `https://youtube-player-pro.app` | Origin YouTube sees as the embedding site; any `https://` domain except youtube.com |

| Method                                      | Description                          |
| ------------------------------------------- | ------------------------------------ |
| `play()` / `pause()` / `stop()`             | Playback                             |
| `seekTo(Duration)`                          | Seek                                 |
| `setVolume(int)`                            | Volume 0-100                         |
| `muteVideo()` / `unMuteVideo()`             | Mute                                 |
| `loadVideoById(id, {startSeconds})`         | Load and play another video          |
| `cueVideoById(id, {startSeconds})`          | Load another video without playing   |
| `enterFullscreen()` / `exitFullscreen()`    | Fullscreen page                      |
| `toggleYouTubeControls()`                   | YouTube's controls on/off            |
| `reload()`                                  | Reload the player                    |

### YoutubePlayerValue

`isReady`, `isPlaying`, `isBuffering`, `playerState`, `position`, `duration`,
`volume`, `isFullscreen`, `videoId`, `hasError`, `errorCode`, `errorMessage`.

### Errors

| `errorCode` | Meaning                                                     |
| ----------- | ----------------------------------------------------------- |
| 2           | Invalid video ID or parameter                               |
| 5           | The video cannot be played in the HTML5 player              |
| 100         | Video removed or private                                    |
| 101, 150    | The owner does not allow the video in embedded players      |
| 152, 153    | YouTube rejected the player configuration (update the package) |

## Troubleshooting

- **"Video player configuration error" / error 152 or 153**: fixed in 1.1.0.
  YouTube rejects a player page with no origin (153) or one claiming to be
  youtube.com (152). The page now loads with its own origin; set
  `YoutubePlayerController(origin: 'https://your-domain.com')` to use your
  app's or site's domain.
- **Error 101 or 150**: the video's owner disabled embedding. Nothing in the
  app can change that.
- **Autoplay does not start**: set `mute: true`.
- **Black player on Android release builds**: the `INTERNET` permission is
  missing from the main manifest.

## License

MIT, see [LICENSE](LICENSE).
