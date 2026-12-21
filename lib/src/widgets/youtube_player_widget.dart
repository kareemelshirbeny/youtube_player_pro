import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../controllers/youtube_player_controller.dart';
import '../models/youtube_player_value.dart';
import 'player_overlays.dart';
import 'player_web_view.dart';
import 'youtube_player_fullscreen.dart';

/// Plays a YouTube video inline.
///
/// ```dart
/// final controller = YoutubePlayerController(videoId: 'dQw4w9WgXcQ');
///
/// YoutubePlayer(controller: controller);
/// ```
class YoutubePlayer extends StatefulWidget {
  /// Controller for managing the player.
  final YoutubePlayerController controller;

  /// Aspect ratio of the player (default: 16:9).
  final double aspectRatio;

  /// Whether [YoutubePlayerController.enterFullscreen] opens the fullscreen
  /// page.
  final bool enableFullscreen;

  /// Background color while loading.
  final Color? backgroundColor;

  /// Widget shown while the player loads.
  final Widget? loadingWidget;

  /// Builds the widget shown when an error occurs.
  ///
  /// When null, a default message is shown.
  final Widget Function(String error)? errorWidget;

  /// Orientations the app allows after fullscreen closes.
  ///
  /// Defaults to all orientations the app declares (an empty list).
  final List<DeviceOrientation> deviceOrientationsAfterFullscreen;

  /// Creates an inline YouTube player.
  const YoutubePlayer({
    super.key,
    required this.controller,
    this.aspectRatio = 16 / 9,
    this.enableFullscreen = true,
    this.backgroundColor,
    this.loadingWidget,
    this.errorWidget,
    this.deviceOrientationsAfterFullscreen = const <DeviceOrientation>[],
  });

  @override
  State<YoutubePlayer> createState() => _YoutubePlayerState();
}

class _YoutubePlayerState extends State<YoutubePlayer> {
  late WebViewController _webViewController;
  bool _isFullscreenOpen = false;

  Color get _background => widget.backgroundColor ?? const Color(0xFF000000);

  @override
  void initState() {
    super.initState();
    _attach(widget.controller);
  }

  @override
  void didUpdateWidget(covariant YoutubePlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.controller, widget.controller)) {
      _detach(oldWidget.controller);
      _attach(widget.controller);
    }
  }

  void _attach(YoutubePlayerController controller) {
    _webViewController = createPlayerWebView(
      controller: controller,
      videoId: controller.value.videoId,
      startSeconds: controller.startSeconds,
      autoPlay: controller.autoPlay,
      playsInline: true,
      backgroundColor: _background,
    );
    controller.setWebViewController(_webViewController);
    controller.addListener(_onControllerChanged);
  }

  void _detach(YoutubePlayerController controller) {
    controller.removeListener(_onControllerChanged);
    controller.removeWebViewController(_webViewController);
  }

  void _onControllerChanged() {
    if (widget.controller.value.isFullscreen &&
        widget.enableFullscreen &&
        !_isFullscreenOpen) {
      _openFullscreen();
    }
  }

  Future<void> _openFullscreen() async {
    if (_isFullscreenOpen || !mounted) return;
    _isFullscreenOpen = true;
    final controller = widget.controller;
    final navigator = Navigator.of(context);
    final wasPlaying = controller.value.isPlaying;
    final startSeconds = controller.value.position.inSeconds;

    await controller.pause();
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    await navigator.push(
      PageRouteBuilder<void>(
        opaque: true,
        fullscreenDialog: true,
        pageBuilder: (context, animation, secondaryAnimation) =>
            YoutubePlayerFullscreen(
          controller: controller,
          startSeconds: startSeconds,
          autoPlay: wasPlaying,
        ),
      ),
    );

    await SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    // Rotate back to portrait first: restoring the app's orientations alone
    // leaves the screen in landscape until the device is turned.
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
    ]);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    await SystemChrome.setPreferredOrientations(
      widget.deviceOrientationsAfterFullscreen,
    );

    // Make the inline WebView active again (the fullscreen one may not be
    // disposed yet) and continue from where fullscreen stopped.
    final resume = controller.value.isPlaying;
    if (mounted) controller.setWebViewController(_webViewController);
    if (controller.value.isFullscreen) controller.exitFullscreen();
    if (!mounted) {
      _isFullscreenOpen = false;
      return;
    }
    await controller.seekTo(controller.value.position);
    if (resume) {
      await controller.play();
    } else {
      await controller.pause();
    }
    _isFullscreenOpen = false;
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: widget.aspectRatio,
      child: ColoredBox(
        color: _background,
        child: Stack(
          fit: StackFit.expand,
          children: [
            WebViewWidget(controller: _webViewController),
            ValueListenableBuilder<YoutubePlayerValue>(
              valueListenable: widget.controller,
              builder: (context, value, _) {
                if (value.hasError) {
                  final message = value.errorMessage ?? 'Unknown error';
                  return widget.errorWidget?.call(message) ??
                      PlayerErrorView(message: message);
                }
                if (!value.isReady) {
                  return widget.loadingWidget ??
                      const Center(child: PlayerLoadingIndicator());
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _detach(widget.controller);
    super.dispose();
  }
}
