import 'dart:async';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../models/youtube_player_value.dart';
import '../utils/youtube_helper.dart';

/// Controller for managing YouTube player
class YoutubePlayerController extends ValueNotifier<YoutubePlayerValue> {
  /// WebView controller for the player
  WebViewController? _webViewController;

  /// Timer for tracking playback position
  Timer? _positionTimer;

  /// Video ID being played
  final String videoId;

  /// Whether to auto play the video
  final bool autoPlay;

  /// Whether to show player controls
  bool showControls;

  /// Whether to hide the share button
  bool hideShareButton;

  /// Whether to hide channel information (name and avatar)
  bool hideChannelInfo;

  /// Whether to hide YouTube logo/watermark
  bool hideYouTubeLogo;

  /// Whether to hide watch later button
  bool hideWatchLater;

  /// Whether to hide cards and annotations
  bool hideCards;

  /// Whether to mute the video
  final bool mute;

  /// Start position in seconds
  final int startSeconds;

  YoutubePlayerController({
    required this.videoId,
    this.autoPlay = false,
    this.showControls = false,
    this.mute = false,
    this.startSeconds = 0,
    this.hideShareButton = false,
    this.hideChannelInfo = false,
    this.hideYouTubeLogo = false,
    this.hideWatchLater = false,
    this.hideCards = false,
  }) : super(YoutubePlayerValue(videoId: videoId)) {
    _initialize();
  }

  /// Initialize the controller
  void _initialize() {
    if (!YoutubeHelper.isValidVideoId(videoId)) {
      value = value.copyWith(
        hasError: true,
        errorMessage: 'Invalid video ID: $videoId',
      );
    }
  }

  /// Sets the WebView controller
  void setWebViewController(WebViewController controller) {
    _webViewController = controller;
    _setupWebViewController();
  }

  /// Setup WebView controller with JavaScript channels
  void _setupWebViewController() {
    if (_webViewController == null) return;

    // Add JavaScript channel for player events
    _webViewController!.addJavaScriptChannel(
      'FlutterChannel',
      onMessageReceived: (JavaScriptMessage message) {
        _handlePlayerEvent(message.message);
      },
    );

    // Start position tracking
    _startPositionTracking();
  }

  /// Handle player events from JavaScript
  void _handlePlayerEvent(String event) {
    try {
      if (event.startsWith('state:')) {
        final state = int.parse(event.split(':')[1]);
        _updatePlayerState(state);
      } else if (event.startsWith('duration:')) {
        final duration = double.parse(event.split(':')[1]);
        value = value.copyWith(duration: Duration(seconds: duration.toInt()));
      } else if (event.startsWith('currentTime:')) {
        final position = double.parse(event.split(':')[1]);
        value = value.copyWith(position: Duration(seconds: position.toInt()));
      } else if (event == 'ready') {
        value = value.copyWith(isReady: true);
      } else if (event.startsWith('error:')) {
        value = value.copyWith(
          hasError: true,
          errorMessage: event.split(':')[1],
        );
      }
    } catch (e) {
      debugPrint('Error handling player event: $e');
    }
  }

  /// Update player state based on YouTube API state code
  void _updatePlayerState(int state) {
    PlayerState playerState;
    bool isPlaying = false;
    bool isBuffering = false;

    switch (state) {
      case -1:
        playerState = PlayerState.unstarted;
        break;
      case 0:
        playerState = PlayerState.ended;
        break;
      case 1:
        playerState = PlayerState.playing;
        isPlaying = true;
        break;
      case 2:
        playerState = PlayerState.paused;
        break;
      case 3:
        playerState = PlayerState.buffering;
        isBuffering = true;
        break;
      case 5:
        playerState = PlayerState.cued;
        break;
      default:
        playerState = PlayerState.unstarted;
    }

    value = value.copyWith(
      playerState: playerState,
      isPlaying: isPlaying,
      isBuffering: isBuffering,
    );
  }

  /// Start tracking playback position
  void _startPositionTracking() {
    _positionTimer?.cancel();
    _positionTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (value.isPlaying && _webViewController != null) {
        _webViewController!.runJavaScript('''
          if (player && player.getCurrentTime) {
            FlutterChannel.postMessage('currentTime:' + player.getCurrentTime());
          }
        ''');
      }
    });
  }

  /// Play the video
  Future<void> play() async {
    if (_webViewController != null) {
      await _webViewController!.runJavaScript('player.playVideo();');
    }
  }

  /// Pause the video
  Future<void> pause() async {
    if (_webViewController != null) {
      await _webViewController!.runJavaScript('player.pauseVideo();');
    }
  }

  /// Toggle between play and pause
  Future<void> togglePlayPause() async {
    if (value.playerState == PlayerState.playing) {
      await pause();
    } else {
      await play();
    }
  }

  /// Stop the video
  Future<void> stop() async {
    if (_webViewController != null) {
      await _webViewController!.runJavaScript('player.stopVideo();');
    }
  }

  /// Seek to a specific position
  Future<void> seekTo(Duration position) async {
    if (_webViewController != null) {
      await _webViewController!.runJavaScript(
        'player.seekTo(${position.inSeconds}, true);',
      );
    }
  }

  /// Mute the video
  Future<void> muteVideo() async {
    if (_webViewController != null) {
      await _webViewController!.runJavaScript('player.mute();');
    }
  }

  /// Unmute the video
  Future<void> unMuteVideo() async {
    if (_webViewController != null) {
      await _webViewController!.runJavaScript('player.unMute();');
    }
  }

  /// Set volume (0-100)
  Future<void> setVolume(int volume) async {
    if (_webViewController != null) {
      final clampedVolume = volume.clamp(0, 100);
      await _webViewController!.runJavaScript(
        'player.setVolume($clampedVolume);',
      );
      // Update value immediately
      value = value.copyWith(volume: clampedVolume);
    }
  }

  /// Toggle fullscreen mode
  void toggleFullscreen() {
    value = value.copyWith(isFullscreen: !value.isFullscreen);
  }

  /// Enter fullscreen mode
  void enterFullscreen() {
    value = value.copyWith(isFullscreen: true);
  }

  /// Exit fullscreen mode
  void exitFullscreen() {
    value = value.copyWith(isFullscreen: false);
  }

  /// Load a new video
  Future<void> loadVideoById(String newVideoId) async {
    if (!YoutubeHelper.isValidVideoId(newVideoId)) {
      value = value.copyWith(
        hasError: true,
        errorMessage: 'Invalid video ID: $newVideoId',
      );
      return;
    }

    if (_webViewController != null) {
      await _webViewController!.runJavaScript(
        'player.loadVideoById("$newVideoId");',
      );
      value = value.copyWith(videoId: newVideoId);
    }
  }

  /// Reload the current video
  Future<void> reload() async {
    if (_webViewController != null) {
      await _webViewController!.reload();
    }
  }

  /// Set YouTube player settings
  Future<void> setYouTubePlayerSettings() async {
    if (_webViewController != null) {
      await _webViewController!.runJavaScript('''
        if (player) {
          // Update player settings
          var playerVars = {
            'controls': ${showControls ? 1 : 0},
            'modestbranding': 1,
            'rel': 0,
            'showinfo': 0,
            'iv_load_policy': 3,
            'cc_load_policy': 0,
            'fs': 1,
            'disablekb': 0,
            'enablejsapi': 1
          };
          
          // Update player with new settings
          player.setOptions(playerVars);
        }
      ''');
    }
  }

  /// Toggle YouTube controls visibility
  Future<void> toggleYouTubeControls() async {
    showControls = !showControls;
    await setYouTubePlayerSettings();
  }

  /// Set specific YouTube control options
  Future<void> setYouTubeControlOptions({
    bool? showControls,
    bool? showProgress,
    bool? showVolume,
    bool? showSettings,
    bool? showAnnotations,
  }) async {
    if (_webViewController != null) {
      await _webViewController!.runJavaScript('''
        if (player) {
          var options = {};
          ${showControls != null ? "options['controls'] = ${showControls ? 1 : 0};" : ''}
          ${showProgress != null ? "options['progress_bar_color'] = '${showProgress ? 'red' : 'transparent'}';" : ''}
          ${showVolume != null ? "options['volume'] = ${showVolume ? 50 : 0};" : ''}
          ${showSettings != null ? "options['showinfo'] = ${showSettings ? 1 : 0};" : ''}
          ${showAnnotations != null ? "options['iv_load_policy'] = ${showAnnotations ? 1 : 3};" : ''}
          
          player.setOptions(options);
        }
      ''');
    }
  }

  @override
  void dispose() {
    _positionTimer?.cancel();
    super.dispose();
  }
}
