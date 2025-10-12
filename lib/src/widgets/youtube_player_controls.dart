import 'dart:async';
import 'package:flutter/material.dart';
import '../controllers/youtube_player_controller.dart';
import '../models/youtube_player_value.dart';

/// Custom player controls widget with play/pause, progress slider, and fullscreen
class YoutubePlayerControls extends StatefulWidget {
  /// Controller for the YouTube player
  final YoutubePlayerController controller;

  /// Whether to enable fullscreen button
  final bool enableFullscreen;

  /// Callback for fullscreen button tap
  final VoidCallback? onFullscreenTap;

  /// Duration after which controls auto-hide
  final Duration hideAfter;

  /// Whether to auto-hide controls
  final bool autoHide;

  /// Background color for the controls bar
  final Color? backgroundColor;

  /// Color for the play/pause and fullscreen icons
  final Color? iconColor;

  /// Color for the progress slider
  final Color? progressColor;

  /// Color for the time text
  final Color? timeTextColor;

  const YoutubePlayerControls({
    super.key,
    required this.controller,
    this.enableFullscreen = true,
    this.onFullscreenTap,
    this.hideAfter = const Duration(seconds: 3),
    this.autoHide = true,
    this.backgroundColor,
    this.iconColor,
    this.progressColor,
    this.timeTextColor,
  });

  @override
  State<YoutubePlayerControls> createState() => _YoutubePlayerControlsState();
}

class _YoutubePlayerControlsState extends State<YoutubePlayerControls> {
  bool _isVisible = true;
  Timer? _hideTimer;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    if (widget.autoHide) {
      _startHideTimer();
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(widget.hideAfter, () {
      if (mounted && !_isDragging) {
        setState(() {
          _isVisible = false;
        });
      }
    });
  }

  void _showControls() {
    if (!_isVisible) {
      setState(() {
        _isVisible = true;
      });
    }
    if (widget.autoHide) {
      _startHideTimer();
    }
  }

  void _togglePlayPause() {
    final value = widget.controller.value;
    if (value.playerState == PlayerState.playing) {
      widget.controller.pause();
    } else {
      widget.controller.play();
    }
    _showControls();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '$hours:${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
    return '${twoDigits(minutes)}:${twoDigits(seconds)}';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        _showControls();
      },
      child: ValueListenableBuilder<YoutubePlayerValue>(
        valueListenable: widget.controller,
        builder: (context, value, child) {
          // Don't show controls if there's an error
          if (value.hasError) return const SizedBox.shrink();

          return AnimatedOpacity(
            opacity: _isVisible ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: Container(
              alignment: Alignment.bottomCenter,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      widget.backgroundColor?.withOpacity(0.7) ??
                          Colors.black.withOpacity(0.7),
                    ],
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Progress slider
                    SliderTheme(
                      data: SliderThemeData(
                        trackHeight: 3,
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 6,
                        ),
                        overlayShape: const RoundSliderOverlayShape(
                          overlayRadius: 14,
                        ),
                        activeTrackColor: widget.progressColor ?? Colors.red,
                        inactiveTrackColor: Colors.white.withOpacity(0.3),
                        thumbColor: widget.progressColor ?? Colors.red,
                        overlayColor: (widget.progressColor ?? Colors.red)
                            .withOpacity(0.3),
                      ),
                      child: Slider(
                        value: value.duration.inMilliseconds > 0
                            ? value.position.inMilliseconds.toDouble().clamp(
                                0.0,
                                value.duration.inMilliseconds.toDouble(),
                              )
                            : 0.0,
                        min: 0.0,
                        max: value.duration.inMilliseconds > 0
                            ? value.duration.inMilliseconds.toDouble()
                            : 100.0,
                        onChangeStart: (newValue) {
                          setState(() {
                            _isDragging = true;
                          });
                          _hideTimer?.cancel();
                        },
                        onChanged: (newValue) {
                          // Update position while dragging (optional visual feedback)
                        },
                        onChangeEnd: (newValue) {
                          setState(() {
                            _isDragging = false;
                          });
                          widget.controller.seekTo(
                            Duration(milliseconds: newValue.toInt()),
                          );
                          if (widget.autoHide) {
                            _startHideTimer();
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Control buttons row
                    Row(
                      children: [
                        // Play/Pause button
                        IconButton(
                          onPressed: _togglePlayPause,
                          icon: Icon(
                            value.playerState == PlayerState.playing
                                ? Icons.pause
                                : Icons.play_arrow,
                            color: widget.iconColor ?? Colors.white,
                            size: 28,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: 16),
                        // Time display
                        Text(
                          value.duration.inMilliseconds > 0
                              ? '${_formatDuration(value.position)} / ${_formatDuration(value.duration)}'
                              : '00:00 / 00:00',
                          style: TextStyle(
                            color: widget.timeTextColor ?? Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        // Fullscreen button
                        if (widget.enableFullscreen)
                          IconButton(
                            onPressed: () {
                              widget.onFullscreenTap?.call();
                              _showControls();
                            },
                            icon: Icon(
                              Icons.fullscreen,
                              color: widget.iconColor ?? Colors.white,
                              size: 28,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
