import 'package:flutter/foundation.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../models/youtube_player_value.dart';
import '../utils/player_html.dart';
import '../utils/youtube_helper.dart';

/// Controls a [YoutubePlayer] widget and exposes its state as a
/// [ValueNotifier] of [YoutubePlayerValue].
class YoutubePlayerController extends ValueNotifier<YoutubePlayerValue> {
  /// WebViews driven by this controller; the last one is active (the
  /// fullscreen page pushes its own on top of the inline one).
  final List<WebViewController> _webViews = <WebViewController>[];

  /// ID of the video the player starts with.
  final String videoId;

  /// Whether to start playing as soon as the player is ready.
  ///
  /// Mobile browsers only autoplay with sound after a user gesture; the
  /// package lifts that restriction on Android and iOS, but set [mute] to be
  /// safe on other platforms.
  final bool autoPlay;

  /// Whether YouTube's own controls are shown.
  ///
  /// Change it at runtime with [toggleYouTubeControls] or
  /// [setYouTubeControlOptions].
  bool showControls;

  /// Whether the video starts muted.
  final bool mute;

  /// Position, in seconds, the video starts at.
  final int startSeconds;

  /// Origin (scheme and host) the player page is loaded with; YouTube sends
  /// it as the embedding site.
  ///
  /// It must be an `https://` URL and must not be youtube.com (error 152).
  /// Use your app's or website's domain, e.g. `https://com.example.myapp` or
  /// `https://example.com`.
  final String origin;

  /// Creates a controller for [videoId].
  YoutubePlayerController({
    required this.videoId,
    this.autoPlay = false,
    this.showControls = true,
    this.mute = false,
    this.startSeconds = 0,
    this.origin = kDefaultPlayerOrigin,
  }) : super(YoutubePlayerValue(videoId: videoId)) {
    if (!YoutubeHelper.isValidVideoId(videoId)) {
      value = value.copyWith(
        hasError: true,
        errorMessage: 'Invalid video ID: $videoId',
      );
    }
  }

  WebViewController? get _active => _webViews.isEmpty ? null : _webViews.last;

  /// Attaches [controller] and makes it the active WebView.
  ///
  /// Called by the package's widgets; you do not need to call it.
  void setWebViewController(WebViewController controller) {
    _webViews.remove(controller);
    _webViews.add(controller);
  }

  /// Detaches [controller]; the previously attached WebView becomes active.
  ///
  /// Called by the package's widgets; you do not need to call it.
  void removeWebViewController(WebViewController controller) {
    _webViews.remove(controller);
  }

  /// Handles a message posted by the player page through the JavaScript
  /// channel of [source]. Messages from a WebView that is not active are
  /// ignored.
  ///
  /// Called by the package's widgets; you do not need to call it.
  void handlePlayerMessage(String message, {WebViewController? source}) {
    if (source != null && !identical(source, _active)) return;
    final separator = message.indexOf(':');
    final name = separator == -1 ? message : message.substring(0, separator);
    final data = separator == -1 ? '' : message.substring(separator + 1);

    switch (name) {
      case 'ready':
        value = value.copyWith(isReady: true);
      case 'state':
        final state = int.tryParse(data);
        if (state != null) _updatePlayerState(state);
      case 'duration':
        final seconds = double.tryParse(data);
        if (seconds != null) {
          value = value.copyWith(duration: _seconds(seconds));
        }
      case 'currentTime':
        final seconds = double.tryParse(data);
        if (seconds != null) {
          value = value.copyWith(position: _seconds(seconds));
        }
      case 'error':
        final code = int.tryParse(data);
        value = value.copyWith(
          hasError: true,
          errorCode: code,
          errorMessage: errorMessageFor(data),
          isPlaying: false,
          isBuffering: false,
        );
    }
  }

  /// Readable message for a YouTube IFrame API error code.
  static String errorMessageFor(String code) {
    switch (code) {
      case '2':
        return 'Invalid video ID or player parameter (error 2).';
      case '5':
        return 'The video cannot be played in the HTML5 player (error 5).';
      case '100':
        return 'Video not found: it was removed or is private (error 100).';
      case '101':
      case '150':
        return 'The owner of this video does not allow it to be played in '
            'embedded players (error $code).';
      case '152':
      case '153':
        return 'YouTube rejected the player configuration (error $code). '
            'Update youtube_player_pro to the latest version.';
      case 'network':
        return 'Could not load the YouTube player. Check the internet '
            'connection.';
      default:
        return 'YouTube player error ($code).';
    }
  }

  static Duration _seconds(double seconds) =>
      Duration(milliseconds: (seconds * 1000).round());

  void _updatePlayerState(int state) {
    final playerState = switch (state) {
      0 => PlayerState.ended,
      1 => PlayerState.playing,
      2 => PlayerState.paused,
      3 => PlayerState.buffering,
      5 => PlayerState.cued,
      _ => PlayerState.unstarted,
    };
    value = value.copyWith(
      playerState: playerState,
      isPlaying: playerState == PlayerState.playing,
      isBuffering: playerState == PlayerState.buffering,
      isReady: true,
      position: playerState == PlayerState.ended ? value.duration : null,
    );
  }

  Future<void> _run(String script) async {
    final webView = _active;
    if (webView == null) return;
    try {
      await webView.runJavaScript('if (window.player) { $script }');
    } catch (e) {
      debugPrint('youtube_player_pro: $e');
    }
  }

  /// Plays the video.
  Future<void> play() => _run('player.playVideo();');

  /// Pauses the video.
  Future<void> pause() => _run('player.pauseVideo();');

  /// Stops the video.
  Future<void> stop() => _run('player.stopVideo();');

  /// Seeks to [position].
  Future<void> seekTo(Duration position) async {
    final seconds = position.inMilliseconds / 1000;
    value = value.copyWith(position: position);
    await _run('player.seekTo($seconds, true);');
  }

  /// Mutes the video.
  Future<void> muteVideo() => _run('player.mute();');

  /// Unmutes the video.
  Future<void> unMuteVideo() => _run('player.unMute();');

  /// Sets the volume (0-100).
  Future<void> setVolume(int volume) async {
    final clamped = volume.clamp(0, 100);
    value = value.copyWith(volume: clamped);
    await _run('player.setVolume($clamped);');
  }

  /// Toggles fullscreen mode.
  void toggleFullscreen() {
    value = value.copyWith(isFullscreen: !value.isFullscreen);
  }

  /// Enters fullscreen mode.
  void enterFullscreen() {
    value = value.copyWith(isFullscreen: true);
  }

  /// Exits fullscreen mode.
  void exitFullscreen() {
    value = value.copyWith(isFullscreen: false);
  }

  /// Loads and plays another video.
  Future<void> loadVideoById(String newVideoId, {int startSeconds = 0}) async {
    if (!YoutubeHelper.isValidVideoId(newVideoId)) {
      value = value.copyWith(
        hasError: true,
        errorMessage: 'Invalid video ID: $newVideoId',
      );
      return;
    }
    value = value.copyWith(
      videoId: newVideoId,
      clearError: true,
      position: Duration(seconds: startSeconds),
      duration: Duration.zero,
    );
    await _run(
      'player.loadVideoById({videoId: "$newVideoId", startSeconds: $startSeconds});',
    );
  }

  /// Cues another video without playing it.
  Future<void> cueVideoById(String newVideoId, {int startSeconds = 0}) async {
    if (!YoutubeHelper.isValidVideoId(newVideoId)) {
      value = value.copyWith(
        hasError: true,
        errorMessage: 'Invalid video ID: $newVideoId',
      );
      return;
    }
    value = value.copyWith(
      videoId: newVideoId,
      clearError: true,
      position: Duration(seconds: startSeconds),
      duration: Duration.zero,
    );
    await _run(
      'player.cueVideoById({videoId: "$newVideoId", startSeconds: $startSeconds});',
    );
  }

  /// Reloads the player page.
  Future<void> reload() async {
    value = value.copyWith(clearError: true, isReady: false);
    await _active?.reload();
  }

  /// Applies [showControls] to the player, keeping the current position.
  Future<void> setYouTubePlayerSettings() async {
    final webView = _active;
    if (webView == null) return;
    await webView.runJavaScript(
      'rebuildPlayer({controls: ${showControls ? 1 : 0}});',
    );
  }

  /// Shows or hides YouTube's own controls.
  Future<void> toggleYouTubeControls() async {
    showControls = !showControls;
    await setYouTubePlayerSettings();
  }

  /// Shows or hides YouTube's own controls.
  ///
  /// The IFrame API only lets the controls be switched as a whole:
  /// [showProgress], [showVolume], [showSettings] and [showAnnotations] are
  /// kept for compatibility and have no effect.
  Future<void> setYouTubeControlOptions({
    bool? showControls,
    @Deprecated('Not supported by the YouTube IFrame API; has no effect.')
    bool? showProgress,
    @Deprecated('Not supported by the YouTube IFrame API; has no effect.')
    bool? showVolume,
    @Deprecated('Not supported by the YouTube IFrame API; has no effect.')
    bool? showSettings,
    @Deprecated('Not supported by the YouTube IFrame API; has no effect.')
    bool? showAnnotations,
  }) async {
    if (showControls == null || showControls == this.showControls) return;
    this.showControls = showControls;
    await setYouTubePlayerSettings();
  }

  @override
  void dispose() {
    _webViews.clear();
    super.dispose();
  }
}
