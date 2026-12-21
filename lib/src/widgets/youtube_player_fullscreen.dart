import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../controllers/youtube_player_controller.dart';
import '../models/youtube_player_value.dart';
import 'player_overlays.dart';
import 'player_web_view.dart';

/// Fullscreen YouTube player page.
///
/// [YoutubePlayer] pushes it when [YoutubePlayerController.enterFullscreen]
/// is called; the video continues from [startSeconds] and, when the page
/// closes, continues inline from where it stopped.
class YoutubePlayerFullscreen extends StatefulWidget {
  /// Controller shared with the inline player.
  final YoutubePlayerController controller;

  /// Position, in seconds, the video continues from. Defaults to the
  /// controller's current position.
  final int? startSeconds;

  /// Whether the video plays as soon as the page opens.
  final bool autoPlay;

  /// Creates the fullscreen page.
  const YoutubePlayerFullscreen({
    super.key,
    required this.controller,
    this.startSeconds,
    this.autoPlay = true,
  });

  @override
  State<YoutubePlayerFullscreen> createState() =>
      _YoutubePlayerFullscreenState();
}

class _YoutubePlayerFullscreenState extends State<YoutubePlayerFullscreen> {
  late final WebViewController _webViewController;
  bool _showClose = true;
  bool _closing = false;
  Timer? _hideTimer;
  Animation<double>? _routeAnimation;

  @override
  void initState() {
    super.initState();
    final controller = widget.controller;
    _webViewController = createPlayerWebView(
      controller: controller,
      videoId: controller.value.videoId,
      startSeconds: widget.startSeconds ?? controller.value.position.inSeconds,
      autoPlay: widget.autoPlay,
      playsInline: true,
      backgroundColor: const Color(0xFF000000),
    );
    controller.setWebViewController(_webViewController);
    controller.addListener(_onControllerChanged);
    _scheduleHide();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animation = ModalRoute.of(context)?.animation;
    if (!identical(animation, _routeAnimation)) {
      _routeAnimation?.removeStatusListener(_onRouteAnimationStatus);
      _routeAnimation = animation?..addStatusListener(_onRouteAnimationStatus);
    }
  }

  void _onRouteAnimationStatus(AnimationStatus status) {
    // The page is closing (back button, gesture or close button): stop
    // listening to this WebView now, before hiding it makes YouTube report
    // "paused", so the inline player resumes in the state fullscreen had.
    if (status == AnimationStatus.reverse) {
      widget.controller.removeWebViewController(_webViewController);
    }
  }

  void _onControllerChanged() {
    // exitFullscreen() called from outside: close the page.
    if (!widget.controller.value.isFullscreen && !_closing && mounted) {
      _close();
    }
  }

  void _close() {
    if (_closing) return;
    _closing = true;
    Navigator.of(context).maybePop();
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _showClose = false);
    });
  }

  void _toggleClose() {
    setState(() => _showClose = !_showClose);
    if (_showClose) _scheduleHide();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF000000),
      child: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            WebViewWidget(controller: _webViewController),
            ValueListenableBuilder<YoutubePlayerValue>(
              valueListenable: widget.controller,
              builder: (context, value, _) {
                if (value.hasError) {
                  return PlayerErrorView(
                    message: value.errorMessage ?? 'Unknown error',
                  );
                }
                if (!value.isReady) {
                  return const Center(child: PlayerLoadingIndicator());
                }
                return const SizedBox.shrink();
              },
            ),
            // Tap strip along the top edge that brings the close button back
            // without stealing taps from the player.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 72,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _toggleClose,
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: AnimatedOpacity(
                opacity: _showClose ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: IgnorePointer(
                  ignoring: !_showClose,
                  child: PlayerCloseButton(onPressed: _close),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _routeAnimation?.removeStatusListener(_onRouteAnimationStatus);
    final controller = widget.controller;
    controller.removeListener(_onControllerChanged);
    controller.removeWebViewController(_webViewController);
    super.dispose();
  }
}
