# Changelog

All notable changes to this project will be documented in this file.

## [1.0.6] - 2025-01-11

### Added

- 🎨 **Custom Player Controls** - Beautiful built-in player controls
  - Sleek bottom control bar with gradient background
  - Play/Pause button with state-aware icon
  - Interactive progress slider for seeking
  - Time display showing "current / total" duration (e.g., "01:23 / 05:45")
  - Fullscreen button integrated into controls
  - Auto-hide after 3 seconds of inactivity
  - Tap anywhere to show controls again
  - Smooth fade in/out animations
  
- 🎮 **Enhanced Controller Methods**:
  - `togglePlayPause()` - Convenient method to toggle playback state
  - Improved position tracking for smooth slider updates

- 🎛️ **Customizable Controls Widget**:
  - `YoutubePlayerControls` - Exportable widget for custom implementations
  - Customizable colors (background, icons, progress, time text)
  - Adjustable auto-hide duration
  - Optional auto-hide behavior
  - Full control over appearance and behavior

### Changed

- 🎯 **Default Behavior**: Custom controls now appear by default when `showControls: false`
- 🎨 **UI Enhancement**: Improved user experience with auto-hiding controls
- 📱 **Demo App**: Updated with toggle switch to compare YouTube vs Custom controls

### Features

**Custom Controls Include:**
- ▶️ Play/Pause button (left side)
- 📊 Progress slider (full width)
- ⏱️ Time display (current / total)
- ⛶ Fullscreen button (right side)
- 👁️ Auto-hide after 3 seconds
- 👆 Tap to show/hide

**Customization Options:**
```dart
YoutubePlayerControls(
  controller: controller,
  enableFullscreen: true,
  hideAfter: Duration(seconds: 3),
  autoHide: true,
  backgroundColor: Colors.black,
  iconColor: Colors.white,
  progressColor: Colors.red,
  timeTextColor: Colors.white,
)
```

### Why This Update?

- ✅ Professional-looking player controls out of the box
- ✅ Better user experience with auto-hide functionality
- ✅ Easy to use with sensible defaults
- ✅ Fully customizable for advanced users
- ✅ Consistent behavior across platforms

## [1.0.5] - 2025-01-11

### Changed

- 🎯 **BREAKING CHANGE**: YouTube elements are now visible by default
  - All YouTube UI elements (Share button, Channel info, YouTube logo, etc.) are now shown by default
  - Users can selectively hide elements using new fine-grained control properties
  - This provides better user experience and more predictable behavior

### Added

- 🎛️ **Fine-grained YouTube Elements Control**:
  - `hideShareButton`: Control Share button visibility
  - `hideChannelInfo`: Control channel name and avatar visibility
  - `hideYouTubeLogo`: Control YouTube logo/watermark visibility
  - `hideWatchLater`: Control Watch Later button visibility
  - `hideCards`: Control cards and annotations visibility
- 🎮 **Dynamic UI Controls**: Added toggle switches in demo app to control each element
- 📱 **Enhanced Demo App**: Updated with comprehensive controls for all YouTube elements

### API Changes

New properties in `YoutubePlayerController`:

```dart
YoutubePlayerController(
  videoId: 'your_video_id',
  hideShareButton: false,    // Show by default
  hideChannelInfo: false,    // Show by default
  hideYouTubeLogo: false,    // Show by default
  hideWatchLater: false,     // Show by default
  hideCards: false,          // Show by default
);
```

## [1.0.3] - 2025-01-11

### Added

- 🚫 **Enhanced Share button hiding** with comprehensive CSS and JavaScript
  - Added extensive CSS selectors to hide all YouTube UI elements
  - Added JavaScript function that runs every 100ms to force-hide elements
  - Covers all possible YouTube player overlays and buttons
  - Includes wildcard selectors for dynamic class names
  - Works in both normal and fullscreen modes

### Improved

- 🎯 **More reliable element hiding** - Now uses multiple hiding strategies:
  - CSS `display: none !important`
  - CSS `visibility: hidden !important`
  - CSS `opacity: 0 !important`
  - CSS `pointer-events: none !important`
  - CSS positioning off-screen (`left: -9999px`)
  - JavaScript interval checking every 100ms
- 🛡️ **Future-proof hiding** - Uses wildcard selectors to catch new YouTube UI elements

## [1.0.2] - 2025-01-11

### Changed

- 🎯 **BREAKING CHANGE**: Changed default value of `showControls` from `true` to `false`
  - This hides YouTube's native controls (including Share button) by default
  - Encourages using the beautiful custom controls instead
  - Users can still enable YouTube controls by setting `showControls: true`
- 📝 Updated documentation to reflect the new default
- 💡 Added helpful tip about custom controls in README

### Added

- 🚫 **Force-hide YouTube Share button** using CSS
  - Added custom CSS rules to hide Share, Watch Later, and other YouTube buttons
  - Works even when `showControls: true`
  - Hides: Share button, Watch Later, Cards, Watermark, Title overlay
  - Provides cleaner player interface
- 🎨 Enhanced player appearance with removed YouTube branding elements

### Why This Change?

- ✅ Removes YouTube's Share button completely (as requested by users)
- ✅ Provides cleaner, more customizable UI
- ✅ Custom controls are more beautiful and feature-rich
- ✅ Users have full control over the player appearance
- ✅ No unwanted YouTube UI elements interfering with custom design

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
- ✅ Cross-platform support (iOS, Android, Web, macOS, Linux, Windows)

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
