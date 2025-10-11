/// Helper class for YouTube related operations
class YoutubeHelper {
  /// Extracts video ID from various YouTube URL formats
  static String? extractVideoId(String url) {
    // Handle various YouTube URL formats
    final patterns = [
      RegExp(r'youtube\.com/watch\?v=([^&]+)'),
      RegExp(r'youtube\.com/embed/([^?]+)'),
      RegExp(r'youtu\.be/([^?]+)'),
      RegExp(r'youtube\.com/v/([^?]+)'),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(url);
      if (match != null && match.groupCount >= 1) {
        return match.group(1);
      }
    }

    // If no pattern matches, assume the string itself is the video ID
    if (url.length == 11 && !url.contains('/') && !url.contains('?')) {
      return url;
    }

    return null;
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

    final queryString = params.entries
        .map((e) => '${e.key}=${e.value}')
        .join('&');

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

/// Thumbnail quality options
enum ThumbnailQuality { low, medium, high, standard, max }
