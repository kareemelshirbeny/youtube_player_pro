import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../controllers/youtube_player_controller.dart';

/// Fullscreen YouTube Player Widget
class YoutubePlayerFullscreen extends StatefulWidget {
  final YoutubePlayerController controller;

  const YoutubePlayerFullscreen({super.key, required this.controller});

  @override
  State<YoutubePlayerFullscreen> createState() =>
      _YoutubePlayerFullscreenState();
}

class _YoutubePlayerFullscreenState extends State<YoutubePlayerFullscreen> {
  late WebViewController _webViewController;
  bool _showControls = true;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
    _hideControlsAfterDelay();
  }

  void _initializeWebView() {
    if (_isInitialized) return;

    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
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
    _isInitialized = true;
  }

  void _hideControlsAfterDelay() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showControls = false;
        });
      }
    });
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });

    if (_showControls) {
      _hideControlsAfterDelay();
    }
  }

  String _getPlayerHtml() {
    final videoId = widget.controller.videoId;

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
                'autoplay': 1,
                'controls': 1,
                'playsinline': 0,
                'modestbranding': 1,
                'rel': 0,
                'fs': 1,
                'enablejsapi': 1,
                'showinfo': 0,
                'iv_load_policy': 3,
                'cc_load_policy': 0,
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
            event.target.playVideo();
          }
          
          function onPlayerStateChange(event) {
            FlutterChannel.postMessage('state:' + event.data);
          }
          
          function onPlayerError(event) {
            FlutterChannel.postMessage('error:' + event.data);
          }
          
          window.player = player;
        </script>
      </body>
      </html>
    ''';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: GestureDetector(
          onTap: _toggleControls,
          child: Stack(
            children: [
              WebViewWidget(controller: _webViewController),

              // Always visible close button
              Positioned(
                top: 40,
                right: 16,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 28,
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    tooltip: 'Exit Fullscreen',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
