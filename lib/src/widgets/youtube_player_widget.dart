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
            widget.controller.value = widget.controller.value.copyWith(
              isReady: true,
            );
          },
          onWebResourceError: (WebResourceError error) {
            widget.controller.value = widget.controller.value.copyWith(
              hasError: true,
              errorMessage: error.description,
            );
          },
        ),
      )
      ..addJavaScriptChannel(
        'FlutterYouTubePlayer',
        onMessageReceived: (JavaScriptMessage message) {
          if (message.message == 'player_ready') {
            widget.controller.value = widget.controller.value.copyWith(
              isReady: true,
            );
          }
        },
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
    final mute = widget.controller.mute ? 1 : 0;
    final start = widget.controller.startSeconds;

    return '''
      <!DOCTYPE html>
      <html>
      <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
        <meta http-equiv="X-UA-Compatible" content="IE=edge">
        <style>
          * { margin: 0; padding: 0; box-sizing: border-box; }
          html, body {
            width: 100%;
            height: 100vh;
            overflow: hidden;
            background: #000;
            position: fixed;
            top: 0;
            left: 0;
          }
          #player {
            position: absolute;
            top: 0;
            left: 0;
            width: 100% !important;
            height: 100% !important;
            z-index: 1;
          }
          iframe {
            width: 100% !important;
            height: 100% !important;
            position: absolute !important;
            top: 0 !important;
            left: 0 !important;
            z-index: 2 !important;
            border: none !important;
            pointer-events: all !important;
          }
          .ytp-chrome-bottom {
            z-index: 10000 !important;
            pointer-events: all !important;
          }
          .ytp-large-play-button {
            z-index: 10000 !important;
            pointer-events: all !important;
            cursor: pointer !important;
          }
          .ytp-play-button {
            z-index: 10000 !important;
            pointer-events: all !important;
            cursor: pointer !important;
          }
          .ytp-chrome-controls {
            z-index: 10000 !important;
            pointer-events: all !important;
          }
          .ytp-share-button {
            display: block !important;
          }
          .ytp-chrome-top {
            display: none !important;
          }
          .ytp-watermark {
            display: block !important;
            opacity: 0.5;
          }
          .ytp-show-cards-title {
            display: none !important;
          }
          .ytp-pause-overlay {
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
              host: 'https://www.youtube-nocookie.com',
              playerVars: {
                'autoplay': $autoPlay,
                'controls': 1,
                'mute': $mute,
                'start': $start,
                'playsinline': 1,
                'modestbranding': 0,
                'rel': 0,
                'showinfo': 1,
                'enablejsapi': 1,
                'fs': 1,
                'origin': window.location.origin,
                'widget_referrer': window.location.origin,
                'iv_load_policy': 3
              },
              events: {
                'onReady': onPlayerReady,
                'onStateChange': onPlayerStateChange,
                'onError': onPlayerError,
                'onIframeAPIReady': function() {
                  if (window.FlutterYouTubePlayer && FlutterYouTubePlayer.postMessage) {
                    FlutterYouTubePlayer.postMessage('api_ready');
                  }
                }
              }
            });
          }
          
          function onPlayerReady(event) {
            if (window.FlutterYouTubePlayer && FlutterYouTubePlayer.postMessage) {
              FlutterYouTubePlayer.postMessage('ready');
              var duration = player.getDuration();
              FlutterYouTubePlayer.postMessage('duration:' + duration);
              FlutterYouTubePlayer.postMessage('player_ready');
            }
          }
          
          function onPlayerStateChange(event) {
            if (window.FlutterYouTubePlayer && FlutterYouTubePlayer.postMessage) {
              FlutterYouTubePlayer.postMessage('state:' + event.data);
            }
          }
          
          function onPlayerError(event) {
            if (window.FlutterYouTubePlayer && FlutterYouTubePlayer.postMessage) {
              FlutterYouTubePlayer.postMessage('error:' + event.data);
            }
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
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
