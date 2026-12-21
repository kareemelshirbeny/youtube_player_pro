import 'package:flutter_test/flutter_test.dart';
import 'package:youtube_player_pro/youtube_player.dart';

void main() {
  group('YoutubeHelper.extractVideoId', () {
    const id = 'dQw4w9WgXcQ';
    const links = <String>[
      id,
      'https://www.youtube.com/watch?v=$id',
      'https://youtube.com/watch?feature=share&v=$id&t=42',
      'https://m.youtube.com/watch?v=$id',
      'https://music.youtube.com/watch?v=$id&list=RD',
      'https://youtu.be/$id',
      'https://youtu.be/$id?si=abc',
      'youtu.be/$id',
      'https://www.youtube.com/embed/$id?autoplay=1',
      'https://www.youtube-nocookie.com/embed/$id',
      'https://www.youtube.com/shorts/$id',
      'https://www.youtube.com/live/$id?feature=share',
      'https://www.youtube.com/v/$id',
      '  $id  ',
    ];

    for (final link in links) {
      test(link, () => expect(YoutubeHelper.extractVideoId(link), id));
    }

    test('returns null for links without a video', () {
      expect(YoutubeHelper.extractVideoId('https://www.youtube.com/'), isNull);
      expect(
        YoutubeHelper.extractVideoId('https://example.com/watch?v=$id'),
        isNull,
      );
      expect(YoutubeHelper.extractVideoId('not a video'), isNull);
      expect(YoutubeHelper.extractVideoId(''), isNull);
    });
  });

  test('isValidVideoId', () {
    expect(YoutubeHelper.isValidVideoId('aqz-KE-bpKQ'), isTrue);
    expect(YoutubeHelper.isValidVideoId('short'), isFalse);
    expect(YoutubeHelper.isValidVideoId('has space!!'), isFalse);
    expect(YoutubeHelper.isValidVideoId(null), isFalse);
  });
}
