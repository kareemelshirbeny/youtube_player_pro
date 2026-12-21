import 'dart:ui' show Color;

import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../controllers/youtube_player_controller.dart';
import '../utils/player_html.dart';

/// Creates a WebView that hosts the player page and reports to [controller].
///
/// Internal to the package.
WebViewController createPlayerWebView({
  required YoutubePlayerController controller,
  required String videoId,
  required int startSeconds,
  required bool autoPlay,
  required bool playsInline,
  required Color backgroundColor,
  void Function()? onPageFinished,
}) {
  PlatformWebViewControllerCreationParams params =
      const PlatformWebViewControllerCreationParams();
  if (WebViewPlatform.instance is WebKitWebViewPlatform) {
    // Without these, iOS opens every video in the native fullscreen player
    // and blocks autoplay.
    params = WebKitWebViewControllerCreationParams(
      allowsInlineMediaPlayback: true,
      mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
    );
  }

  final webView = WebViewController.fromPlatformCreationParams(params);
  final platform = webView.platform;
  if (platform is AndroidWebViewController) {
    platform.setMediaPlaybackRequiresUserGesture(false);
  }

  webView
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setBackgroundColor(backgroundColor)
    ..addJavaScriptChannel(
      kPlayerChannelName,
      onMessageReceived: (message) =>
          controller.handlePlayerMessage(message.message, source: webView),
    )
    ..setNavigationDelegate(
      NavigationDelegate(
        onPageFinished: (_) => onPageFinished?.call(),
        onNavigationRequest: (request) {
          // Keep the player page: links inside the player (YouTube logo,
          // channel name, end screen) must not replace it.
          if (!request.isMainFrame ||
              request.url == controller.origin ||
              request.url == '${controller.origin}/' ||
              request.url.startsWith('about:')) {
            return NavigationDecision.navigate;
          }
          return NavigationDecision.prevent;
        },
        onWebResourceError: (error) {
          if (error.isForMainFrame ?? true) {
            controller.handlePlayerMessage('error:network', source: webView);
          }
        },
      ),
    )
    ..loadHtmlString(
      buildPlayerHtml(
        videoId: videoId,
        autoPlay: autoPlay,
        mute: controller.mute,
        startSeconds: startSeconds,
        showControls: controller.showControls,
        playsInline: playsInline,
      ),
      baseUrl: controller.origin,
    );

  return webView;
}
