/// Helper class for YouTube related operations
class YoutubeHelper {
  /// Extracts the video ID from a YouTube URL or returns [url] itself when it
  /// is already an 11-character video ID.
  ///
  /// Supports `watch?v=`, `youtu.be/`, `embed/`, `shorts/`, `live/`, `v/`,
  /// mobile (`m.`), music and `youtube-nocookie.com` links. Returns null when
  /// no video ID is found.
  static String? extractVideoId(String url) {
    final input = url.trim();
    if (isValidVideoId(input)) return input;

    final uri = Uri.tryParse(input.contains('://') ? input : 'https://$input');
    if (uri == null) return null;
    final host = uri.host.toLowerCase();

    String? candidate;
    if (host == 'youtu.be' || host.endsWith('.youtu.be')) {
      candidate = uri.pathSegments.isEmpty ? null : uri.pathSegments.first;
    } else if (host.endsWith('youtube.com') ||
        host.endsWith('youtube-nocookie.com')) {
      candidate = uri.queryParameters['v'];
      final segments = uri.pathSegments;
      if (candidate == null && segments.length >= 2) {
        const prefixes = {'embed', 'shorts', 'live', 'v', 'e'};
        if (prefixes.contains(segments.first)) candidate = segments[1];
      }
    }

    return isValidVideoId(candidate) ? candidate : null;
  }

  /// Generates the YouTube embed URL
  static String getEmbedUrl(
    String videoId, {
    bool autoPlay = false,
    bool showControls = true,
    bool enableJavaScript = true,
    bool mute = false,
    int startSeconds = 0,
  }) {
    final params = <String, String>{
      'enablejsapi': enableJavaScript ? '1' : '0',
      'autoplay': autoPlay ? '1' : '0',
      'controls': showControls ? '1' : '0',
      'mute': mute ? '1' : '0',
      'playsinline': '1',
      'modestbranding': '1',
      'rel': '0',
      'origin': 'https://www.youtube.com',
    };

    if (startSeconds > 0) {
      params['start'] = startSeconds.toString();
    }

    final queryString =
        params.entries.map((e) => '${e.key}=${e.value}').join('&');

    return 'https://www.youtube.com/embed/$videoId?$queryString';
  }

  /// Generates thumbnail URL for a video
  static String getThumbnailUrl(
    String videoId, {
    ThumbnailQuality quality = ThumbnailQuality.high,
  }) {
    switch (quality) {
      case ThumbnailQuality.low:
        return 'https://img.youtube.com/vi/$videoId/default.jpg';
      case ThumbnailQuality.medium:
        return 'https://img.youtube.com/vi/$videoId/mqdefault.jpg';
      case ThumbnailQuality.high:
        return 'https://img.youtube.com/vi/$videoId/hqdefault.jpg';
      case ThumbnailQuality.standard:
        return 'https://img.youtube.com/vi/$videoId/sddefault.jpg';
      case ThumbnailQuality.max:
        return 'https://img.youtube.com/vi/$videoId/maxresdefault.jpg';
    }
  }

  /// Validates if a string is a valid YouTube video ID
  static bool isValidVideoId(String? videoId) {
    if (videoId == null || videoId.isEmpty) return false;
    return RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(videoId);
  }
}

/// Thumbnail quality options.
enum ThumbnailQuality {
  /// 120x90 (`default.jpg`).
  low,

  /// 320x180 (`mqdefault.jpg`).
  medium,

  /// 480x360 (`hqdefault.jpg`).
  high,

  /// 640x480 (`sddefault.jpg`); not available for every video.
  standard,

  /// Up to 1280x720 (`maxresdefault.jpg`); not available for every video.
  max,
}
