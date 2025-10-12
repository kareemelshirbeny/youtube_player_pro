import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../controllers/youtube_player_controller.dart';
import 'youtube_player_fullscreen.dart';
import 'youtube_player_controls.dart';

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
          .ytp-gradient-top,
          .ytp-chrome-top,
          .ytp-title,
          .ytp-title-text,
          .ytp-show-cards-title,
          .ytp-videowall-still,
          .ytp-ce-element,
          .ytp-impression-link,
          .ytp-suggested-action,
          .ytp-pause-overlay-container,
          .ytp-pause-overlay,
          .ytp-related-on-error-overlay,
          .ytp-endscreen-content,
          .ytp-endscreen-paginate,
          .ytp-endscreen-element,
          .ytp-endscreen-next,
          .ytp-endscreen-previous,
          .ytp-suggestion-link,
          .ytp-suggestion-overlay,
          .ytp-impression-link-content,
          .ytp-videowall-still-info,
          .ytp-videowall-still-info-content,
          .ytp-videowall-still-info-title,
          .ytp-videowall-still-info-author,
          .ytp-videowall-still-info-duration,
          .ytp-videowall-still-info-live,
          .ytp-videowall-still-info-live-text,
          .ytp-videowall-still-info-live-icon,
          .ytp-videowall-still-info-live-icon-container {
            display: none !important;
            visibility: hidden !important;
            opacity: 0 !important;
            pointer-events: none !important;
            width: 0 !important;
            height: 0 !important;
            position: absolute !important;
            left: -9999px !important;
            top: -9999px !important;
            z-index: -1 !important;
          }
          
          /* Force hide any remaining elements */
          [class*="ytp-"][class*="share"],
          [class*="ytp-"][class*="watch-later"],
          [class*="ytp-"][class*="cards"],
          [class*="ytp-"][class*="watermark"],
          [class*="ytp-"][class*="title"],
          [class*="ytp-"][class*="chrome-top"],
          [class*="ytp-"][class*="ce-element"],
          [class*="ytp-"][class*="impression"],
          [class*="ytp-"][class*="suggested"],
          [class*="ytp-"][class*="pause-overlay"],
          [class*="ytp-"][class*="related"],
          [class*="ytp-"][class*="endscreen"],
          [class*="ytp-"][class*="suggestion"],
          [class*="ytp-"][class*="videowall"],
          /* Hide specific YouTube elements that appear */
          .ytp-videowall-still-info-channel,
          .ytp-videowall-still-info-channel-name,
          .ytp-videowall-still-info-channel-logo,
          .ytp-videowall-still-info-channel-icon,
          .ytp-videowall-still-info-channel-avatar,
          .ytp-videowall-still-info-channel-thumbnail,
          .ytp-videowall-still-info-channel-image,
          .ytp-videowall-still-info-channel-picture,
          .ytp-channel-logo,
          .ytp-channel-name,
          .ytp-channel-info,
          .ytp-channel,
          .ytp-branding-logo,
          .ytp-branding,
          .ytp-branding-logo-container,
          .ytp-branding-container,
          /* Hide any element with YouTube branding */
          [class*="ytp-"][class*="branding"],
          [class*="ytp-"][class*="channel"],
          [aria-label*="Channel"],
          [title*="Channel"],
          [alt*="Channel"],
          [aria-label*="Share"],
          [title*="Share"],
          [alt*="Share"] {
            display: none !important;
            visibility: hidden !important;
            opacity: 0 !important;
            pointer-events: none !important;
            width: 0 !important;
            height: 0 !important;
            position: absolute !important;
            left: -9999px !important;
            top: -9999px !important;
            z-index: -1 !important;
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
          
          // YouTube hiding configuration
          const hideConfig = {
            hideShareButton: ${widget.controller.hideShareButton},
            hideChannelInfo: ${widget.controller.hideChannelInfo},
            hideYouTubeLogo: ${widget.controller.hideYouTubeLogo},
            hideWatchLater: ${widget.controller.hideWatchLater},
            hideCards: ${widget.controller.hideCards}
          };
          
          function hideYouTubeElements() {
            // Hide share button if configured
            if (hideConfig.hideShareButton) {
              const shareSelectors = [
                '.ytp-share-button',
                '[class*="ytp-"][class*="share"]',
                '[aria-label*="Share"]',
                '[title*="Share"]',
                '[alt*="Share"]'
              ];
              shareSelectors.forEach(selector => {
                const elements = document.querySelectorAll(selector);
                elements.forEach(el => {
                  el.style.display = 'none';
                  el.style.visibility = 'hidden';
                  el.style.opacity = '0';
                  el.style.pointerEvents = 'none';
                });
              });
            }
            
            // Hide channel info if configured
            if (hideConfig.hideChannelInfo) {
              const channelSelectors = [
                '.ytp-videowall-still-info-channel',
                '.ytp-videowall-still-info-channel-name',
                '.ytp-videowall-still-info-channel-logo',
                '.ytp-videowall-still-info-channel-icon',
                '.ytp-videowall-still-info-channel-avatar',
                '.ytp-videowall-still-info-channel-thumbnail',
                '.ytp-videowall-still-info-channel-image',
                '.ytp-videowall-still-info-channel-picture',
                '.ytp-channel-logo',
                '.ytp-channel-name',
                '.ytp-channel-info',
                '.ytp-channel',
                '[class*="ytp-"][class*="channel"]',
                '[aria-label*="Channel"]',
                '[title*="Channel"]',
                '[alt*="Channel"]'
              ];
              channelSelectors.forEach(selector => {
                const elements = document.querySelectorAll(selector);
                elements.forEach(el => {
                  el.style.display = 'none';
                  el.style.visibility = 'hidden';
                  el.style.opacity = '0';
                  el.style.pointerEvents = 'none';
                });
              });
            }
            
            // Hide YouTube logo/watermark if configured
            if (hideConfig.hideYouTubeLogo) {
              const logoSelectors = [
                '.ytp-branding-logo',
                '.ytp-branding',
                '.ytp-branding-logo-container',
                '.ytp-branding-container',
                '.ytp-watermark',
                '[class*="ytp-"][class*="branding"]',
                '[class*="ytp-"][class*="watermark"]',
                '[class*="ytp-"][class*="logo"]'
              ];
              logoSelectors.forEach(selector => {
                const elements = document.querySelectorAll(selector);
                elements.forEach(el => {
                  el.style.display = 'none';
                  el.style.visibility = 'hidden';
                  el.style.opacity = '0';
                  el.style.pointerEvents = 'none';
                });
              });
            }
            
            // Hide watch later button if configured
            if (hideConfig.hideWatchLater) {
              const watchLaterSelectors = [
                '.ytp-watch-later-button',
                '[class*="ytp-"][class*="watch-later"]',
                '[aria-label*="Watch later"]',
                '[title*="Watch later"]',
                '[alt*="Watch later"]'
              ];
              watchLaterSelectors.forEach(selector => {
                const elements = document.querySelectorAll(selector);
                elements.forEach(el => {
                  el.style.display = 'none';
                  el.style.visibility = 'hidden';
                  el.style.opacity = '0';
                  el.style.pointerEvents = 'none';
                });
              });
            }
            
            // Hide cards and annotations if configured
            if (hideConfig.hideCards) {
              const cardsSelectors = [
                '.ytp-cards-button',
                '.ytp-show-cards-title',
                '.ytp-videowall-still',
                '.ytp-ce-element',
                '.ytp-impression-link',
                '.ytp-suggested-action',
                '.ytp-pause-overlay-container',
                '.ytp-pause-overlay',
                '.ytp-related-on-error-overlay',
                '.ytp-endscreen-content',
                '.ytp-endscreen-paginate',
                '.ytp-endscreen-element',
                '.ytp-endscreen-next',
                '.ytp-endscreen-previous',
                '.ytp-suggestion-link',
                '.ytp-suggestion-overlay',
                '.ytp-impression-link-content',
                '.ytp-videowall-still-info',
                '.ytp-videowall-still-info-content',
                '.ytp-videowall-still-info-title',
                '.ytp-videowall-still-info-author',
                '.ytp-videowall-still-info-duration',
                '.ytp-videowall-still-info-live',
                '.ytp-videowall-still-info-live-text',
                '.ytp-videowall-still-info-live-icon',
                '.ytp-videowall-still-info-live-icon-container',
                '[class*="ytp-"][class*="cards"]',
                '[class*="ytp-"][class*="ce-element"]',
                '[class*="ytp-"][class*="impression"]',
                '[class*="ytp-"][class*="suggested"]',
                '[class*="ytp-"][class*="pause-overlay"]',
                '[class*="ytp-"][class*="related"]',
                '[class*="ytp-"][class*="endscreen"]',
                '[class*="ytp-"][class*="suggestion"]',
                '[class*="ytp-"][class*="videowall"]'
              ];
              cardsSelectors.forEach(selector => {
                const elements = document.querySelectorAll(selector);
                elements.forEach(el => {
                  el.style.display = 'none';
                  el.style.visibility = 'hidden';
                  el.style.opacity = '0';
                  el.style.pointerEvents = 'none';
                });
              });
            }
          }
          
          // Call hideYouTubeElements immediately and on interval
          hideYouTubeElements();
          setInterval(hideYouTubeElements, 100);
          
          // Add MutationObserver to watch for dynamically added elements
          const observer = new MutationObserver(function(mutations) {
            mutations.forEach(function(mutation) {
              if (mutation.type === 'childList') {
                mutation.addedNodes.forEach(function(node) {
                  if (node.nodeType === 1) { // Element node
                    hideYouTubeElements();
                  }
                });
              }
            });
          });
          
          // Start observing
          observer.observe(document.body, {
            childList: true,
            subtree: true,
            attributes: true,
            attributeFilter: ['class', 'style']
          });
          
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
                // Show custom controls when YouTube controls are disabled
                if (!widget.controller.showControls)
                  YoutubePlayerControls(
                    controller: widget.controller,
                    enableFullscreen: widget.enableFullscreen,
                    onFullscreenTap: () {
                      if (!_isFullscreenOpen) {
                        widget.controller.enterFullscreen();
                      }
                    },
                  ),
                // Show standalone fullscreen button when YouTube controls are enabled
                if (widget.controller.showControls && widget.enableFullscreen)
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
