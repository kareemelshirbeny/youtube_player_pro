import 'package:flutter_test/flutter_test.dart';
import 'package:youtube_player_pro/src/utils/player_html.dart';
import 'package:youtube_player_pro/youtube_player.dart';

void main() {
  group('YoutubePlayerController events', () {
    late YoutubePlayerController controller;

    setUp(() => controller = YoutubePlayerController(videoId: 'dQw4w9WgXcQ'));
    tearDown(() => controller.dispose());

    test('ready, duration and position', () {
      controller.handlePlayerMessage('ready');
      controller.handlePlayerMessage('duration:212.061');
      controller.handlePlayerMessage('currentTime:12.5');
      expect(controller.value.isReady, isTrue);
      expect(controller.value.duration, const Duration(milliseconds: 212061));
      expect(controller.value.position, const Duration(milliseconds: 12500));
    });

    test('state codes', () {
      controller.handlePlayerMessage('state:1');
      expect(controller.value.playerState, PlayerState.playing);
      expect(controller.value.isPlaying, isTrue);

      controller.handlePlayerMessage('state:3');
      expect(controller.value.isBuffering, isTrue);
      expect(controller.value.isPlaying, isFalse);

      controller.handlePlayerMessage('state:2');
      expect(controller.value.playerState, PlayerState.paused);

      controller.handlePlayerMessage('state:0');
      expect(controller.value.playerState, PlayerState.ended);
    });

    test('errors carry a code and a readable message', () {
      controller.handlePlayerMessage('error:150');
      expect(controller.value.hasError, isTrue);
      expect(controller.value.errorCode, 150);
      expect(controller.value.errorMessage, contains('embedded'));
    });

    test('malformed messages are ignored', () {
      controller.handlePlayerMessage('state:abc');
      controller.handlePlayerMessage('duration:');
      controller.handlePlayerMessage('unknown');
      expect(controller.value.hasError, isFalse);
      expect(controller.value.playerState, PlayerState.unstarted);
    });

    test('loading a new video clears the previous error', () async {
      controller.handlePlayerMessage('error:100');
      await controller.loadVideoById('jNQXAC9IVRw');
      expect(controller.value.hasError, isFalse);
      expect(controller.value.errorMessage, isNull);
      expect(controller.value.videoId, 'jNQXAC9IVRw');
    });

    test('an invalid video ID is reported', () {
      final invalid = YoutubePlayerController(videoId: 'bad');
      expect(invalid.value.hasError, isTrue);
      invalid.dispose();
    });

    test('fullscreen flags', () {
      controller.enterFullscreen();
      expect(controller.value.isFullscreen, isTrue);
      controller.toggleFullscreen();
      expect(controller.value.isFullscreen, isFalse);
    });

    test('volume is clamped', () async {
      await controller.setVolume(150);
      expect(controller.value.volume, 100);
      await controller.setVolume(-5);
      expect(controller.value.volume, 0);
    });
  });

  group('player page', () {
    test('posts to the channel the widgets listen on', () {
      final html = buildPlayerHtml(videoId: 'dQw4w9WgXcQ');
      expect(html, contains('$kPlayerChannelName.postMessage'));
      expect(html, isNot(contains('FlutterChannel')));
    });

    test('passes the options to the player', () {
      final html = buildPlayerHtml(
        videoId: 'dQw4w9WgXcQ',
        autoPlay: true,
        mute: true,
        startSeconds: 30,
        showControls: false,
      );
      expect(html, contains('"videoId":"dQw4w9WgXcQ"'));
      expect(html, contains('"autoplay":1'));
      expect(html, contains('"mute":1'));
      expect(html, contains('"start":30'));
      expect(html, contains('"controls":0'));
      expect(html, contains('"playsinline":1'));
    });
  });
}
