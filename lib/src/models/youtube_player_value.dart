/// The current state of a YouTube player.
class YoutubePlayerValue {
  /// Whether the video is playing.
  final bool isPlaying;

  /// Whether the player is in fullscreen mode.
  final bool isFullscreen;

  /// Whether the player is ready.
  final bool isReady;

  /// Whether an error occurred.
  final bool hasError;

  /// Readable message of the last error, if any.
  final String? errorMessage;

  /// YouTube IFrame API error code of the last error, if any
  /// (2, 5, 100, 101, 150, 152, 153).
  final int? errorCode;

  /// Current playback position.
  final Duration position;

  /// Total duration of the video.
  final Duration duration;

  /// Whether the video is buffering.
  final bool isBuffering;

  /// Current player state.
  final PlayerState playerState;

  /// ID of the video being played.
  final String videoId;

  /// Volume level (0-100).
  final int volume;

  /// Creates a player value.
  const YoutubePlayerValue({
    this.isPlaying = false,
    this.isFullscreen = false,
    this.isReady = false,
    this.hasError = false,
    this.errorMessage,
    this.errorCode,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.isBuffering = false,
    this.playerState = PlayerState.unstarted,
    this.videoId = '',
    this.volume = 100,
  });

  /// Returns a copy with the given fields replaced.
  ///
  /// Pass `clearError: true` to reset [hasError], [errorMessage] and
  /// [errorCode].
  YoutubePlayerValue copyWith({
    bool? isPlaying,
    bool? isFullscreen,
    bool? isReady,
    bool? hasError,
    String? errorMessage,
    int? errorCode,
    bool clearError = false,
    Duration? position,
    Duration? duration,
    bool? isBuffering,
    PlayerState? playerState,
    String? videoId,
    int? volume,
  }) {
    return YoutubePlayerValue(
      isPlaying: isPlaying ?? this.isPlaying,
      isFullscreen: isFullscreen ?? this.isFullscreen,
      isReady: isReady ?? this.isReady,
      hasError: hasError ?? (clearError ? false : this.hasError),
      errorMessage: errorMessage ?? (clearError ? null : this.errorMessage),
      errorCode: errorCode ?? (clearError ? null : this.errorCode),
      position: position ?? this.position,
      duration: duration ?? this.duration,
      isBuffering: isBuffering ?? this.isBuffering,
      playerState: playerState ?? this.playerState,
      videoId: videoId ?? this.videoId,
      volume: volume ?? this.volume,
    );
  }

  @override
  String toString() =>
      'YoutubePlayerValue(videoId: $videoId, state: $playerState, '
      'position: $position, duration: $duration, isReady: $isReady, '
      'hasError: $hasError, errorCode: $errorCode)';
}

/// YouTube player states.
enum PlayerState {
  /// The video has not started yet.
  unstarted,

  /// The video ended.
  ended,

  /// The video is playing.
  playing,

  /// The video is paused.
  paused,

  /// The video is buffering.
  buffering,

  /// The video is cued and ready to play.
  cued,
}
