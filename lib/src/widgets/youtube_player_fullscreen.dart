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
