/// Represents the current state of the YouTube player
class YoutubePlayerValue {
  /// Whether the video is playing
  final bool isPlaying;

  /// Whether the player is in fullscreen mode
  final bool isFullscreen;

  /// Whether the player is ready
  final bool isReady;

  /// Whether the player has an error
  final bool hasError;

  /// Error message if any
  final String? errorMessage;

  /// Current playback position in seconds
  final Duration position;

  /// Total duration of the video in seconds
  final Duration duration;

  /// Whether the video is buffering
  final bool isBuffering;

  /// Current player state
  final PlayerState playerState;

  /// Video ID
  final String videoId;

  /// Current volume (0-100)
  final int volume;

  const YoutubePlayerValue({
    this.isPlaying = false,
    this.isFullscreen = false,
    this.isReady = false,
    this.hasError = false,
    this.errorMessage,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.isBuffering = false,
    this.playerState = PlayerState.unstarted,
    this.videoId = '',
    this.volume = 100,
  });

  YoutubePlayerValue copyWith({
    bool? isPlaying,
    bool? isFullscreen,
    bool? isReady,
    bool? hasError,
    String? errorMessage,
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
      hasError: hasError ?? this.hasError,
      errorMessage: errorMessage ?? this.errorMessage,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      isBuffering: isBuffering ?? this.isBuffering,
      playerState: playerState ?? this.playerState,
      videoId: videoId ?? this.videoId,
      volume: volume ?? this.volume,
    );
  }
}

/// YouTube player states
enum PlayerState { unstarted, ended, playing, paused, buffering, cued }
