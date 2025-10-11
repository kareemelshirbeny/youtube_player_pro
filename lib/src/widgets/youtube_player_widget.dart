import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../controllers/youtube_player_controller.dart';
import 'youtube_player_fullscreen.dart';

/// YouTube Player Widget
class YoutubePlayer extends StatefulWidget {
  /// Controller for managing the player
  final YoutubePlayerController controller;

  /// Aspect ratio of the player (default: 16:9)
  final double aspectRatio;

  /// Whether to enable fullscreen mode
  final bool enableFullscreen;

  /// Background color when loading
  final Color? backgroundColor;

  /// Widget to show while loading
  final Widget? loadingWidget;

  /// Widget to show on error
  final Widget Function(String error)? errorWidget;

  const YoutubePlayer({
    super.key,
    required this.controller,
    this.aspectRatio = 16 / 9,
    this.enableFullscreen = true,
    this.backgroundColor,
    this.loadingWidget,
    this.errorWidget,
  });

  @override
  State<YoutubePlayer> createState() => _YoutubePlayerState();
}

class _YoutubePlayerState extends State<YoutubePlayer> {
  late WebViewController _webViewController;
  bool _isWebViewReady = false;
  bool _isFullscreenOpen = false;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
    _listenToFullscreenChanges();
  }

  void _initializeWebView() {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(widget.backgroundColor ?? Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (String url) {
            setState(() {
              _isWebViewReady = true;
            });
          },
          onWebResourceError: (WebResourceError error) {
            widget.controller.value = widget.controller.value.copyWith(
              hasError: true,
              errorMessage: error.description,
            );
          },
        ),
      )
      ..loadHtmlString(_getPlayerHtml());

    widget.controller.setWebViewController(_webViewController);
  }

  void _listenToFullscreenChanges() {
    widget.controller.addListener(() {
      if (widget.controller.value.isFullscreen &&
          widget.enableFullscreen &&
          !_isFullscreenOpen) {
        _openFullscreen();
      }
    });
  }

  Future<void> _openFullscreen() async {
    if (_isFullscreenOpen) return; // Prevent multiple opens

    setState(() {
      _isFullscreenOpen = true;
    });

    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    if (!mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            YoutubePlayerFullscreen(controller: widget.controller),
        fullscreenDialog: true,
      ),
    );

    // Reset orientation and system UI when exiting fullscreen
    await SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    widget.controller.exitFullscreen();

    setState(() {
      _isFullscreenOpen = false;
    });
  }

  String _getPlayerHtml() {
    final videoId = widget.controller.videoId;
    final autoPlay = widget.controller.autoPlay ? 1 : 0;
    final controls = widget.controller.showControls ? 1 : 0;
    final mute = widget.controller.mute ? 1 : 0;
    final start = widget.controller.startSeconds;

    return '''
      <!DOCTYPE html>
      <html>
      <head>
        <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
        <style>
          * { margin: 0; padding: 0; }
          body { background-color: #000; overflow: hidden; }
          #player { width: 100vw; height: 100vh; }
          
          /* Hide YouTube share and other buttons */
          .ytp-chrome-top-buttons,
          .ytp-share-button,
          .ytp-watch-later-button,
          .ytp-title-link,
          .ytp-watermark,
          .ytp-cards-button,
          .ytp-gradient-top {
            display: none !important;
            visibility: hidden !important;
            opacity: 0 !important;
            pointer-events: none !important;
          }
          
          /* Hide title and branding */
          .ytp-title,
          .ytp-title-text,
          .ytp-chrome-top {
            display: none !important;
          }
        </style>
      </head>
      <body>
        <div id="player"></div>
        <script>
          var tag = document.createElement('script');
          tag.src = "https://www.youtube.com/iframe_api";
          var firstScriptTag = document.getElementsByTagName('script')[0];
          firstScriptTag.parentNode.insertBefore(tag, firstScriptTag);
          
          var player;
          function onYouTubeIframeAPIReady() {
            player = new YT.Player('player', {
              videoId: '$videoId',
              playerVars: {
                'autoplay': $autoPlay,
                'controls': $controls,
                'mute': $mute,
                'start': $start,
                'playsinline': 1,
                'modestbranding': 1,
                'rel': 0,
                'enablejsapi': 1,
                'origin': window.location.origin,
                'showinfo': 0,
                'iv_load_policy': 3,
                'cc_load_policy': 0,
                'fs': 1,
                'disablekb': 0
              },
              events: {
                'onReady': onPlayerReady,
                'onStateChange': onPlayerStateChange,
                'onError': onPlayerError
              }
            });
          }
          
          function onPlayerReady(event) {
            FlutterChannel.postMessage('ready');
            var duration = player.getDuration();
            FlutterChannel.postMessage('duration:' + duration);
          }
          
          function onPlayerStateChange(event) {
            FlutterChannel.postMessage('state:' + event.data);
          }
          
          function onPlayerError(event) {
            FlutterChannel.postMessage('error:' + event.data);
          }
          
          // Expose player to global scope for external control
          window.player = player;
        </script>
      </body>
      </html>
    ''';
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.controller,
      builder: (context, value, child) {
        return AspectRatio(
          aspectRatio: widget.aspectRatio,
          child: Container(
            color: widget.backgroundColor ?? Colors.black,
            child: Stack(
              children: [
                WebViewWidget(controller: _webViewController),
                if (!_isWebViewReady || !value.isReady)
                  widget.loadingWidget ??
                      const Center(
                        child: CircularProgressIndicator(color: Colors.red),
                      ),
                if (value.hasError && widget.errorWidget != null)
                  widget.errorWidget!(value.errorMessage ?? 'Unknown error'),
                if (widget.enableFullscreen)
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: _buildFullscreenButton(),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFullscreenButton() {
    return Material(
      color: Colors.black54,
      borderRadius: BorderRadius.circular(4),
      child: InkWell(
        onTap: () {
          if (!_isFullscreenOpen) {
            widget.controller.enterFullscreen();
          }
        },
        child: const Padding(
          padding: EdgeInsets.all(8.0),
          child: Icon(Icons.fullscreen, color: Colors.white, size: 24),
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
