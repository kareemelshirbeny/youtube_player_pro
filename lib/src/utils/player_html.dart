/// Builds the HTML page that hosts the YouTube IFrame player.
///
/// Internal to the package: not exported from `youtube_player.dart`.
library;

import 'dart:convert';

/// Name of the JavaScript channel the page posts player events to.
const String kPlayerChannelName = 'FlutterYouTubePlayer';

/// Default origin the player page is loaded with.
///
/// YouTube refuses embeds from a page with no origin (error 153, what a page
/// loaded with `loadHtmlString` and no base URL has) and from a page that
/// claims to be youtube.com itself (error 152).
const String kDefaultPlayerOrigin = 'https://youtube-player-pro.app';

/// Returns the HTML page that creates and drives the player.
String buildPlayerHtml({
  required String videoId,
  bool autoPlay = false,
  bool mute = false,
  int startSeconds = 0,
  bool showControls = true,
  bool playsInline = true,
  String host = 'https://www.youtube.com',
}) {
  final options = jsonEncode(<String, Object>{
    'videoId': videoId,
    'autoplay': autoPlay ? 1 : 0,
    'mute': mute ? 1 : 0,
    'start': startSeconds < 0 ? 0 : startSeconds,
    'controls': showControls ? 1 : 0,
    'playsinline': playsInline ? 1 : 0,
  });

  return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    html, body { width: 100%; height: 100%; overflow: hidden; background: #000; }
    #container, #player, iframe {
      position: absolute; top: 0; left: 0;
      width: 100% !important; height: 100% !important; border: none;
    }
  </style>
</head>
<body>
  <div id="container"><div id="player"></div></div>
  <script>
    var player = null;
    var lastDuration = -1;
    var options = $options;

    function post(message) {
      if (window.$kPlayerChannelName && $kPlayerChannelName.postMessage) {
        $kPlayerChannelName.postMessage(message);
      }
    }

    function postDuration() {
      if (!player || !player.getDuration) return;
      var duration = player.getDuration();
      if (duration > 0 && duration !== lastDuration) {
        lastDuration = duration;
        post('duration:' + duration);
      }
    }

    function createPlayer() {
      if (player && player.destroy) {
        player.destroy();
      }
      lastDuration = -1;
      document.getElementById('container').innerHTML = '<div id="player"></div>';
      player = new YT.Player('player', {
        videoId: options.videoId,
        host: '$host',
        playerVars: {
          'autoplay': options.autoplay,
          'mute': options.mute,
          'start': options.start,
          'controls': options.controls,
          'playsinline': options.playsinline,
          'rel': 0,
          'fs': 1,
          'iv_load_policy': 3,
          'enablejsapi': 1,
          'origin': window.location.origin,
          'widget_referrer': window.location.origin
        },
        events: {
          'onReady': function () {
            post('ready');
            postDuration();
          },
          'onStateChange': function (event) {
            post('state:' + event.data);
            postDuration();
          },
          'onError': function (event) {
            post('error:' + event.data);
          }
        }
      });
      window.player = player;
    }

    // Recreates the player with new options (e.g. controls on/off), keeping
    // the current position unless a start is given.
    function rebuildPlayer(changes) {
      var wasPlaying = player && player.getPlayerState && player.getPlayerState() === 1;
      if (player && player.getCurrentTime) {
        options.start = Math.floor(player.getCurrentTime());
      }
      for (var key in changes) { options[key] = changes[key]; }
      options.autoplay = wasPlaying ? 1 : options.autoplay;
      createPlayer();
    }

    function onYouTubeIframeAPIReady() {
      createPlayer();
    }

    setInterval(function () {
      if (player && player.getPlayerState && player.getPlayerState() === 1) {
        post('currentTime:' + player.getCurrentTime());
      }
    }, 500);

    var tag = document.createElement('script');
    tag.src = 'https://www.youtube.com/iframe_api';
    tag.onerror = function () { post('error:network'); };
    document.head.appendChild(tag);
  </script>
</body>
</html>
''';
}
