# Changelog

All notable changes to this project will be documented in this file.

## [1.1.0] - 2026-12-21

### Fixed

- Videos fail with "Video player configuration error" (YouTube error 152/153):
  the player page now loads with its own `https://` origin (configurable
  with `YoutubePlayerController(origin:)`).
- Player events never reached the controller (the page posted to a channel
  nobody listened on): `isPlaying`, `position`, `duration`, `playerState` and
  errors now update.
- iOS opened every video in the native fullscreen player and blocked
  autoplay; Android blocked autoplay.
- After closing fullscreen, `play`/`pause`/`seekTo` drove the closed page;
  fullscreen also restarted the video from 0. Fullscreen now continues from
  the same second and the inline player resumes where fullscreen stopped.
- `exitFullscreen()` now closes the fullscreen page, and inline playback
  resumes when leaving fullscreen with the Back button or gesture.
- Listener leak and `setState` after dispose in `YoutubePlayer`; swapping the
  controller of a mounted `YoutubePlayer` now works.
- The loading spinner stayed forever on errors; errors are now shown by
  default with a readable message.
- `showControls` was ignored; `toggleYouTubeControls()` and
  `setYouTubeControlOptions(showControls:)` now switch YouTube's controls,
  keeping the position.
- Links inside the player (YouTube logo, end screen) no longer replace the
  player page.
- `seekTo` and `position` keep milliseconds.

### Added

- `package:youtube_player_pro/youtube_player_pro.dart` import (the old
  `youtube_player.dart` import still works).
- `YoutubePlayer.deviceOrientationsAfterFullscreen`; leaving fullscreen
  rotates back to portrait first.
- `cueVideoById`, `YoutubePlayerValue.errorCode`, `copyWith(clearError:)`.
- `YoutubeHelper.extractVideoId` understands `shorts/`, `live/`, mobile,
  music and `youtube-nocookie.com` links and `v=` anywhere in the query.
- Unit tests.

### Changed

- The demo app moved from `lib/main.dart` to `example/`; the package no
  longer ships an app, platform folders or `cupertino_icons`.
- Widgets no longer import Material.
- Supported platforms are stated accurately: Android, iOS, macOS.
- Lower minimum: Dart 3.4 / Flutter 3.22.
- `showProgress`, `showVolume`, `showSettings` and `showAnnotations` of
  `setYouTubeControlOptions` are deprecated: the IFrame API does not support
  them.

## [1.0.5] - 2025-10-12

- Published from the 1.0.x line (YouTube elements visibility options).

## [1.0.1] - 2025-01-11

### Changed

- 📹 Updated README with YouTube preview video instead of local file (saves space)
- 🔗 Added clickable demo video thumbnail
- 📝 Improved documentation with embedded YouTube Shorts demo

### Fixed

- Optimized package size by using YouTube-hosted preview video

## [1.0.0] - 2025-01-11

### 🎉 First Stable Release

This is the first stable release of YouTube Player Pro!

### Features

- ✅ Stable and production-ready
- ✅ Full documentation and examples
- ✅ Comprehensive error handling
- ✅ Cross-platform support (iOS, Android, macOS)

### Changed

- Updated version to 1.0.0 (stable release)
- Finalized API and documentation

## [0.1.0] - 2025-01-11 (Beta)

### Added

- Initial release of YouTube Player Pro package
- YouTube video playback with WebView integration
- Fullscreen mode support with landscape orientation
- Custom player controls with beautiful UI
- Volume control (mute/unmute)
- Playback controls (play, pause, stop)
- Seek controls (forward/backward 10 seconds)
- Progress bar with real-time position tracking
- Player state management (playing, paused, buffering, etc.)
- Video thumbnail generation
- Video ID extraction from YouTube URLs
- Error handling and loading states
- Customizable player controls visibility
- YouTube native controls customization options
- Always-visible exit button in fullscreen mode
- Support for iOS, Android, Web, macOS, Linux, and Windows

### Features

- **Fullscreen Support**: Seamless fullscreen experience with landscape orientation
- **Custom Controls**: Beautiful, customizable player controls
- **Volume Control**: Easy mute/unmute functionality
- **Progress Tracking**: Real-time video position and duration display
- **YouTube Settings**: Control native YouTube player features
- **Cross-Platform**: Works on all Flutter-supported platforms

### Dependencies

- `webview_flutter: ^4.10.0`
- `webview_flutter_android: ^4.0.0`
- `webview_flutter_wkwebview: ^3.16.0`

### Known Issues

- None at this time

### Coming Soon

- Playlist support
- Quality selection
- Playback speed control
- Picture-in-picture mode
- Chromecast support
