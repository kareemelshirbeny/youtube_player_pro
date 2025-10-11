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
          
          /* Hide YouTube share and other buttons - More comprehensive */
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
          .ytp-videowall-still-info-live-icon-container,
          .ytp-videowall-still-info-live-icon-container svg,
          .ytp-videowall-still-info-live-icon-container path,
          .ytp-videowall-still-info-live-icon-container circle,
          .ytp-videowall-still-info-live-icon-container rect,
          .ytp-videowall-still-info-live-icon-container polygon,
          .ytp-videowall-still-info-live-icon-container line,
          .ytp-videowall-still-info-live-icon-container polyline,
          .ytp-videowall-still-info-live-icon-container ellipse,
          .ytp-videowall-still-info-live-icon-container text,
          .ytp-videowall-still-info-live-icon-container g,
          .ytp-videowall-still-info-live-icon-container defs,
          .ytp-videowall-still-info-live-icon-container clipPath,
          .ytp-videowall-still-info-live-icon-container mask,
          .ytp-videowall-still-info-live-icon-container linearGradient,
          .ytp-videowall-still-info-live-icon-container radialGradient,
          .ytp-videowall-still-info-live-icon-container stop,
          .ytp-videowall-still-info-live-icon-container filter,
          .ytp-videowall-still-info-live-icon-container feGaussianBlur,
          .ytp-videowall-still-info-live-icon-container feOffset,
          .ytp-videowall-still-info-live-icon-container feFlood,
          .ytp-videowall-still-info-live-icon-container feComposite,
          .ytp-videowall-still-info-live-icon-container feMerge,
          .ytp-videowall-still-info-live-icon-container feMergeNode,
          .ytp-videowall-still-info-live-icon-container feColorMatrix,
          .ytp-videowall-still-info-live-icon-container feBlend,
          .ytp-videowall-still-info-live-icon-container feImage,
          .ytp-videowall-still-info-live-icon-container feComponentTransfer,
          .ytp-videowall-still-info-live-icon-container feFuncA,
          .ytp-videowall-still-info-live-icon-container feFuncR,
          .ytp-videowall-still-info-live-icon-container feFuncG,
          .ytp-videowall-still-info-live-icon-container feFuncB,
          .ytp-videowall-still-info-live-icon-container feConvolveMatrix,
          .ytp-videowall-still-info-live-icon-container feMorphology,
          .ytp-videowall-still-info-live-icon-container feTurbulence,
          .ytp-videowall-still-info-live-icon-container feDisplacementMap,
          .ytp-videowall-still-info-live-icon-container feSpecularLighting,
          .ytp-videowall-still-info-live-icon-container feDiffuseLighting,
          .ytp-videowall-still-info-live-icon-container feSpotLight,
          .ytp-videowall-still-info-live-icon-container fePointLight,
          .ytp-videowall-still-info-live-icon-container feDistantLight,
          .ytp-videowall-still-info-live-icon-container feAreaLight,
          .ytp-videowall-still-info-live-icon-container feAmbientLight,
          .ytp-videowall-still-info-live-icon-container feDirectionalLight,
          .ytp-videowall-still-info-live-icon-container feSpotLight,
          .ytp-videowall-still-info-live-icon-container fePointLight,
          .ytp-videowall-still-info-live-icon-container feDistantLight,
          .ytp-videowall-still-info-live-icon-container feAreaLight,
          .ytp-videowall-still-info-live-icon-container feAmbientLight,
          .ytp-videowall-still-info-live-icon-container feDirectionalLight {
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
          
          /* Hide all overlays and info */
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
          [class*="ytp-"][class*="branding"],
          [class*="ytp-"][class*="channel"],
          [class*="ytp-"][class*="logo"],
          [class*="ytp-"][class*="name"],
          [class*="ytp-"][class*="info"],
          [class*="ytp-"][class*="avatar"],
          [class*="ytp-"][class*="thumbnail"],
          [class*="ytp-"][class*="image"],
          [class*="ytp-"][class*="picture"],
          [class*="ytp-"][class*="badge"],
          [class*="ytp-"][class*="verified"],
          [class*="ytp-"][class*="subscriber"],
          [class*="ytp-"][class*="view"],
          [class*="ytp-"][class*="like"],
          [class*="ytp-"][class*="dislike"],
          [class*="ytp-"][class*="comment"],
          [class*="ytp-"][class*="subscribe"],
          [class*="ytp-"][class*="notification"],
          [class*="ytp-"][class*="bell"],
          [class*="ytp-"][class*="settings"],
          [class*="ytp-"][class*="menu"],
          [class*="ytp-"][class*="more"],
          [class*="ytp-"][class*="options"],
          [class*="ytp-"][class*="actions"],
          [class*="ytp-"][class*="controls"] {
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
          
          /* Hide any element that contains specific text or has specific attributes */
          [aria-label*="Share"],
          [aria-label*="Watch later"],
          [aria-label*="Subscribe"],
          [aria-label*="Channel"],
          [title*="Share"],
          [title*="Watch later"],
          [title*="Subscribe"],
          [title*="Channel"],
          [alt*="Share"],
          [alt*="Watch later"],
          [alt*="Subscribe"],
          [alt*="Channel"] {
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
          
          function hideYouTubeElements() {
            // Hide share button and other elements
            const selectors = [
              // Original YouTube player elements
              '.ytp-chrome-top-buttons',
              '.ytp-share-button',
              '.ytp-watch-later-button',
              '.ytp-title-link',
              '.ytp-watermark',
              '.ytp-cards-button',
              '.ytp-gradient-top',
              '.ytp-chrome-top',
              '.ytp-title',
              '.ytp-title-text',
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
              // Additional specific selectors for visible elements
              '.ytp-branding-logo',
              '.ytp-branding',
              '.ytp-branding-logo-container',
              '.ytp-branding-container',
              '.ytp-channel-logo',
              '.ytp-channel-name',
              '.ytp-channel-info',
              '.ytp-channel',
              '.ytp-videowall-still-info-channel',
              '.ytp-videowall-still-info-channel-name',
              '.ytp-videowall-still-info-channel-logo',
              '.ytp-videowall-still-info-channel-icon',
              '.ytp-videowall-still-info-channel-avatar',
              '.ytp-videowall-still-info-channel-thumbnail',
              '.ytp-videowall-still-info-channel-image',
              '.ytp-videowall-still-info-channel-picture',
              '.ytp-videowall-still-info-channel-badge',
              '.ytp-videowall-still-info-channel-verified',
              '.ytp-videowall-still-info-channel-subscriber-count',
              '.ytp-videowall-still-info-channel-subscribers',
              '.ytp-videowall-still-info-channel-views',
              '.ytp-videowall-still-info-channel-view-count',
              '.ytp-videowall-still-info-channel-likes',
              '.ytp-videowall-still-info-channel-like-count',
              '.ytp-videowall-still-info-channel-dislikes',
              '.ytp-videowall-still-info-channel-dislike-count',
              '.ytp-videowall-still-info-channel-comments',
              '.ytp-videowall-still-info-channel-comment-count',
              '.ytp-videowall-still-info-channel-share',
              '.ytp-videowall-still-info-channel-share-button',
              '.ytp-videowall-still-info-channel-watch-later',
              '.ytp-videowall-still-info-channel-watch-later-button',
              '.ytp-videowall-still-info-channel-playlist',
              '.ytp-videowall-still-info-channel-playlist-button',
              '.ytp-videowall-still-info-channel-subscribe',
              '.ytp-videowall-still-info-channel-subscribe-button',
              '.ytp-videowall-still-info-channel-notification',
              '.ytp-videowall-still-info-channel-notification-button',
              '.ytp-videowall-still-info-channel-bell',
              '.ytp-videowall-still-info-channel-bell-button',
              '.ytp-videowall-still-info-channel-settings',
              '.ytp-videowall-still-info-channel-settings-button',
              '.ytp-videowall-still-info-channel-menu',
              '.ytp-videowall-still-info-channel-menu-button',
              '.ytp-videowall-still-info-channel-more',
              '.ytp-videowall-still-info-channel-more-button',
              '.ytp-videowall-still-info-channel-options',
              '.ytp-videowall-still-info-channel-options-button',
              '.ytp-videowall-still-info-channel-actions',
              '.ytp-videowall-still-info-channel-actions-container',
              '.ytp-videowall-still-info-channel-controls',
              '.ytp-videowall-still-info-channel-controls-container'
            ];
            
            selectors.forEach(selector => {
              const elements = document.querySelectorAll(selector);
              elements.forEach(el => {
                el.style.display = 'none';
                el.style.visibility = 'hidden';
                el.style.opacity = '0';
                el.style.pointerEvents = 'none';
                el.style.width = '0';
                el.style.height = '0';
                el.style.position = 'absolute';
                el.style.left = '-9999px';
                el.style.top = '-9999px';
                el.style.zIndex = '-1';
              });
            });
            
            // Also hide any elements with class names containing these keywords
            const keywordSelectors = [
              '[class*="ytp-"][class*="share"]',
              '[class*="ytp-"][class*="watch-later"]',
              '[class*="ytp-"][class*="cards"]',
              '[class*="ytp-"][class*="watermark"]',
              '[class*="ytp-"][class*="title"]',
              '[class*="ytp-"][class*="chrome-top"]',
              '[class*="ytp-"][class*="ce-element"]',
              '[class*="ytp-"][class*="impression"]',
              '[class*="ytp-"][class*="suggested"]',
              '[class*="ytp-"][class*="pause-overlay"]',
              '[class*="ytp-"][class*="related"]',
              '[class*="ytp-"][class*="endscreen"]',
              '[class*="ytp-"][class*="suggestion"]',
              '[class*="ytp-"][class*="videowall"]'
            ];
            
            keywordSelectors.forEach(selector => {
              const elements = document.querySelectorAll(selector);
              elements.forEach(el => {
                el.style.display = 'none';
                el.style.visibility = 'hidden';
                el.style.opacity = '0';
                el.style.pointerEvents = 'none';
                el.style.width = '0';
                el.style.height = '0';
                el.style.position = 'absolute';
                el.style.left = '-9999px';
                el.style.top = '-9999px';
                el.style.zIndex = '-1';
              });
            });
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
