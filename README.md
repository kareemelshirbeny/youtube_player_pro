# YouTube Player Pro for Flutter

A powerful and customizable YouTube player package for Flutter with fullscreen support, custom controls, and seamless WebView integration.

[![pub package](https://img.shields.io/pub/v/youtube_player_pro.svg)](https://pub.dev/packages/youtube_player_pro)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

## 🎬 Preview

<div align="center">
  <a href="https://youtube.com/shorts/YAx3tXVHPmI">
    <img src="https://img.youtube.com/vi/YAx3tXVHPmI/maxresdefault.jpg" alt="YouTube Player Pro Demo" width="600" />
  </a>
  <p><strong>▶️ <a href="https://youtube.com/shorts/YAx3tXVHPmI">Watch Demo Video on YouTube</a></strong></p>
</div>

## Features

✨ **Rich Feature Set**

- 🎥 Play YouTube videos using WebView
- 📺 Fullscreen mode with landscape orientation
- 🎨 **Beautiful custom player controls (NEW!)**
  - Auto-hide after 3 seconds
  - Play/Pause button
  - Interactive progress slider with time display
  - Fullscreen button
  - Fully customizable appearance
- 🔊 Volume control (mute/unmute)
- ⏯️ Playback controls (play, pause, stop, togglePlayPause)
- ⏭️ Seek controls (forward/backward 10 seconds)
- 📊 Real-time progress bar
- 🎬 Player state management
- 🖼️ Video thumbnail generation
- 🔗 URL to video ID extraction
- ⚙️ Customizable YouTube player settings
- 🚪 Always-visible exit button in fullscreen
- 🌐 Cross-platform support (iOS, Android, Web, macOS, Linux, Windows)

## Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  youtube_player_pro: ^1.0.6
```

Then run:

```bash
flutter pub get
```

## Platform-Specific Setup

### Android

Add the following to your `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

### iOS

Add the following to your `ios/Runner/Info.plist`:

```xml
<key>io.flutter.embedded_views_preview</key>
<true/>
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

## Usage

### Basic Example

```dart
import 'package:flutter/material.dart';
import 'package:youtube_player_pro/youtube_player.dart';

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      videoId: 'dQw4w9WgXcQ',
      autoPlay: true,
      showControls: false,      // Use custom controls
      hideShareButton: false,   // Show Share button
      hideChannelInfo: true,    // Hide channel info
      hideYouTubeLogo: false,   // Show YouTube logo
      hideWatchLater: true,     // Hide Watch Later button
      hideCards: true,          // Hide cards and annotations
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

### Advanced Usage with Custom Controls

```dart
import 'package:flutter/material.dart';
import 'package:youtube_player_pro/youtube_player.dart';

class AdvancedPlayer extends StatefulWidget {
  @override
  _AdvancedPlayerState createState() => _AdvancedPlayerState();
}

class _AdvancedPlayerState extends State<AdvancedPlayer> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      videoId: 'L3NJkkOC4Ko',
      autoPlay: false,
      // showControls: false by default (recommended for custom controls)
      mute: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // YouTube Player
          YoutubePlayer(
            controller: _controller,
            enableFullscreen: true,
            backgroundColor: Colors.black,
          ),

          // Custom Controls
          ValueListenableBuilder(
            valueListenable: _controller,
            builder: (context, value, child) {
              return Column(
                children: [
                  // Progress Bar
                  Slider(
                    value: value.position.inSeconds.toDouble(),
                    max: value.duration.inSeconds.toDouble(),
                    onChanged: (val) {
                      _controller.seekTo(Duration(seconds: val.toInt()));
                    },
                  ),

                  // Control Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: Icon(Icons.replay_10),
                        onPressed: () {
                          final newPos = value.position - Duration(seconds: 10);
                          _controller.seekTo(newPos);
                        },
                      ),
                      IconButton(
                        icon: Icon(
                          value.isPlaying ? Icons.pause : Icons.play_arrow,
                        ),
                        onPressed: () {
                          if (value.isPlaying) {
                            _controller.pause();
                          } else {
                            _controller.play();
                          }
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.forward_10),
                        onPressed: () {
                          final newPos = value.position + Duration(seconds: 10);
                          _controller.seekTo(newPos);
                        },
                      ),
                      IconButton(
                        icon: Icon(
                          value.volume > 0 ? Icons.volume_up : Icons.volume_off,
                        ),
                        onPressed: () {
                          if (value.volume > 0) {
                            _controller.setVolume(0);
                          } else {
                            _controller.setVolume(100);
                          }
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.fullscreen),
                        onPressed: () {
                          _controller.enterFullscreen();
                        },
                      ),
                    ],
                  ),
                ],
              );
            },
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

### Custom Player Controls (NEW!)

The package now includes beautiful built-in custom controls that appear by default when `showControls: false`. They auto-hide after 3 seconds and reappear when you tap the player.

**Default Usage (Automatic):**

```dart
final controller = YoutubePlayerController(
  videoId: 'dQw4w9WgXcQ',
  showControls: false, // Custom controls will appear automatically
);

// The player will show custom controls with:
// - Play/Pause button
// - Progress slider
// - Time display (01:23 / 05:45)
// - Fullscreen button
// - Auto-hide after 3 seconds
```

**Custom Controls Customization:**

If you want to build your own custom controls, you can use the `YoutubePlayerControls` widget:

```dart
YoutubePlayer(
  controller: _controller,
  aspectRatio: 16 / 9,
  enableFullscreen: true,
  customControls: YoutubePlayerControls(
    controller: _controller,
    enableFullscreen: true,
    hideAfter: Duration(seconds: 5), // Custom hide duration
    autoHide: true,
    backgroundColor: Colors.black87,
    iconColor: Colors.white,
    progressColor: Colors.blue,
    timeTextColor: Colors.white70,
  ),
);
```

**Replace with Your Own Controls:**

Set `showControls: true` to use YouTube's native controls, or build completely custom controls:

```dart
Stack(
  children: [
    YoutubePlayer(
      controller: _controller,
      aspectRatio: 16 / 9,
    ),
    // Your custom controls here
    Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: YourCustomControls(),
    ),
  ],
)
```

### Extract Video ID from URL

```dart
String? videoId = YoutubeHelper.extractVideoId('https://www.youtube.com/watch?v=dQw4w9WgXcQ');
// Returns: 'dQw4w9WgXcQ'
```

### Get Thumbnail URL

```dart
String thumbnailUrl = YoutubeHelper.getThumbnailUrl(
  'dQw4w9WgXcQ',
  quality: ThumbnailQuality.high,
);
```

## API Reference

### YoutubePlayerController

| Property          | Type   | Default | Description                                   |
| ----------------- | ------ | ------- | --------------------------------------------- |
| `videoId`         | String | -       | YouTube video ID (required)                   |
| `autoPlay`        | bool   | `false` | Auto-play video on load                       |
| `showControls`    | bool   | `false` | Show YouTube native controls (false = custom) |
| `mute`            | bool   | `false` | Mute video on load                            |
| `startSeconds`    | int    | `0`     | Start position in seconds                     |
| `hideShareButton` | bool   | `false` | Hide YouTube Share button                     |
| `hideChannelInfo` | bool   | `false` | Hide channel name and avatar                  |
| `hideYouTubeLogo` | bool   | `false` | Hide YouTube logo/watermark                   |
| `hideWatchLater`  | bool   | `false` | Hide Watch Later button                       |
| `hideCards`       | bool   | `false` | Hide cards and annotations                    |

> **💡 Tip**: `showControls` is set to `false` by default to hide YouTube's native controls and encourage using the beautiful custom controls instead!

### Fine-grained Element Control

You can selectively hide specific YouTube elements:

```dart
// Hide only the Share button and channel info
final controller = YoutubePlayerController(
  videoId: 'your_video_id',
  hideShareButton: true,     // Hide Share button
  hideChannelInfo: true,     // Hide channel name and avatar
  hideYouTubeLogo: false,    // Keep YouTube logo visible
  hideWatchLater: false,     // Keep Watch Later button visible
  hideCards: false,          // Keep cards visible
);

// Hide everything for a clean interface
final cleanController = YoutubePlayerController(
  videoId: 'your_video_id',
  hideShareButton: true,     // Hide Share button
  hideChannelInfo: true,     // Hide channel info
  hideYouTubeLogo: true,     // Hide YouTube logo
  hideWatchLater: true,      // Hide Watch Later button
  hideCards: true,           // Hide cards and annotations
);
```

| Method                  | Description               |
| ----------------------- | ------------------------- |
| `play()`                | Start video playback      |
| `pause()`               | Pause video playback      |
| `togglePlayPause()`     | Toggle play/pause (NEW!)  |
| `stop()`                | Stop video playback       |
| `seekTo(Duration)`      | Seek to specific position |
| `setVolume(int)`        | Set volume (0-100)        |
| `muteVideo()`           | Mute the video            |
| `unMuteVideo()`         | Unmute the video          |
| `enterFullscreen()`     | Enter fullscreen mode     |
| `exitFullscreen()`      | Exit fullscreen mode      |
| `loadVideoById(String)` | Load new video            |

### YoutubePlayerControls (NEW!)

Beautiful custom player controls widget with auto-hide functionality.

| Property            | Type       | Default              | Description                           |
| ------------------- | ---------- | -------------------- | ------------------------------------- |
| `controller`        | Controller | required             | YouTube player controller             |
| `enableFullscreen`  | bool       | `true`               | Show fullscreen button                |
| `onFullscreenTap`   | Callback?  | `null`               | Fullscreen button callback            |
| `hideAfter`         | Duration   | `3 seconds`          | Duration before auto-hide             |
| `autoHide`          | bool       | `true`               | Enable auto-hide                      |
| `backgroundColor`   | Color?     | `Black with opacity` | Background color                      |
| `iconColor`         | Color?     | `White`              | Icon color                            |
| `progressColor`     | Color?     | `Red`                | Progress slider color                 |
| `timeTextColor`     | Color?     | `White`              | Time display color                    |

**Features:**
- ▶️ Play/Pause button with state-aware icon
- 📊 Interactive progress slider
- ⏱️ Time display (current / total)
- ⛶ Fullscreen button
- 👁️ Auto-hide after 3 seconds
- 👆 Tap to show/hide
- 🎨 Fully customizable appearance

### YoutubePlayerValue

| Property       | Type        | Description               |
| -------------- | ----------- | ------------------------- |
| `isPlaying`    | bool        | Is video playing          |
| `isFullscreen` | bool        | Is in fullscreen mode     |
| `isReady`      | bool        | Is player ready           |
| `hasError`     | bool        | Has error occurred        |
| `errorMessage` | String?     | Error message if any      |
| `position`     | Duration    | Current playback position |
| `duration`     | Duration    | Total video duration      |
| `isBuffering`  | bool        | Is video buffering        |
| `playerState`  | PlayerState | Current player state      |
| `volume`       | int         | Current volume (0-100)    |

## 📸 Preview / معاينة

### Video Demo / فيديو توضيحي

[![Watch Demo](https://img.youtube.com/vi/YAx3tXVHPmI/0.jpg)](https://youtube.com/shorts/YAx3tXVHPmI)

**[▶️ Watch Full Demo on YouTube](https://youtube.com/shorts/YAx3tXVHPmI)**

### Features in Action / المميزات في العمل

- ✅ YouTube video playback
- ✅ Custom player controls with beautiful UI
- ✅ Fullscreen mode with landscape orientation
- ✅ Volume control (mute/unmute)
- ✅ Seek controls (forward/backward)
- ✅ Real-time progress tracking
- ✅ Always-visible exit button in fullscreen

### Screenshots

Coming soon...

## Example App

Check out the [example app](example/) for a complete implementation.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

If you like this package, please give it a ⭐ on [GitHub](https://github.com/karimelsherbinii/youtube_player_pro)!

## Acknowledgments

- Built with [webview_flutter](https://pub.dev/packages/webview_flutter)
- Uses YouTube iFrame API

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for a detailed list of changes.
