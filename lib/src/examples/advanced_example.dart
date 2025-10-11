import 'package:flutter/material.dart';
import '../controllers/youtube_player_controller.dart';
import '../widgets/youtube_player_widget.dart';
import '../utils/youtube_helper.dart';

/// Advanced example showing all features of YouTube Player
class AdvancedYoutubePlayerExample extends StatefulWidget {
  const AdvancedYoutubePlayerExample({super.key});

  @override
  State<AdvancedYoutubePlayerExample> createState() =>
      _AdvancedYoutubePlayerExampleState();
}

class _AdvancedYoutubePlayerExampleState
    extends State<AdvancedYoutubePlayerExample> {
  late YoutubePlayerController _controller;
  bool _isMuted = false;
  double _volume = 100;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      videoId: 'dQw4w9WgXcQ',
      autoPlay: false,
      showControls: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Advanced YouTube Player')),
      body: Column(
        children: [
          // Player
          YoutubePlayer(
            controller: _controller,
            aspectRatio: 16 / 9,
            enableFullscreen: true,
          ),

          // Advanced Controls
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Player Status
                  _buildStatusSection(),

                  const Divider(height: 32),

                  // Playback Controls
                  _buildPlaybackControls(),

                  const Divider(height: 32),

                  // Volume Controls
                  _buildVolumeControls(),

                  const Divider(height: 32),

                  // Seek Controls
                  _buildSeekControls(),

                  const Divider(height: 32),

                  // Video Info
                  _buildVideoInfo(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusSection() {
    return ValueListenableBuilder(
      valueListenable: _controller,
      builder: (context, value, child) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Player Status',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _buildStatusRow('State', value.playerState.name),
                _buildStatusRow('Playing', value.isPlaying.toString()),
                _buildStatusRow('Buffering', value.isBuffering.toString()),
                _buildStatusRow('Ready', value.isReady.toString()),
                _buildStatusRow('Fullscreen', value.isFullscreen.toString()),
                _buildStatusRow(
                  'Position',
                  '${_formatDuration(value.position)} / ${_formatDuration(value.duration)}',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value),
        ],
      ),
    );
  }

  Widget _buildPlaybackControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Playback Controls',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ValueListenableBuilder(
          valueListenable: _controller,
          builder: (context, value, child) {
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _controller.play(),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Play'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _controller.pause(),
                  icon: const Icon(Icons.pause),
                  label: const Text('Pause'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _controller.stop(),
                  icon: const Icon(Icons.stop),
                  label: const Text('Stop'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _controller.reload(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reload'),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildVolumeControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Volume Controls',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            IconButton(
              onPressed: () {
                setState(() {
                  _isMuted = !_isMuted;
                  if (_isMuted) {
                    _controller.muteVideo();
                  } else {
                    _controller.unMuteVideo();
                  }
                });
              },
              icon: Icon(_isMuted ? Icons.volume_off : Icons.volume_up),
            ),
            Expanded(
              child: Slider(
                value: _volume,
                min: 0,
                max: 100,
                divisions: 100,
                label: _volume.round().toString(),
                onChanged: (value) {
                  setState(() {
                    _volume = value;
                    _controller.setVolume(value.toInt());
                    if (value > 0 && _isMuted) {
                      _isMuted = false;
                      _controller.unMuteVideo();
                    }
                  });
                },
              ),
            ),
            Text('${_volume.round()}'),
          ],
        ),
      ],
    );
  }

  Widget _buildSeekControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Seek Controls',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ValueListenableBuilder(
          valueListenable: _controller,
          builder: (context, value, child) {
            return Column(
              children: [
                Slider(
                  value: value.position.inSeconds.toDouble(),
                  min: 0,
                  max: value.duration.inSeconds.toDouble() > 0
                      ? value.duration.inSeconds.toDouble()
                      : 1,
                  onChanged: (seconds) {
                    _controller.seekTo(Duration(seconds: seconds.toInt()));
                  },
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    ElevatedButton(
                      onPressed: () => _controller.seekTo(Duration.zero),
                      child: const Text('Start'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        final newPos =
                            value.position - const Duration(seconds: 10);
                        _controller.seekTo(
                          newPos.isNegative ? Duration.zero : newPos,
                        );
                      },
                      child: const Text('-10s'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        _controller.seekTo(
                          value.position + const Duration(seconds: 10),
                        );
                      },
                      child: const Text('+10s'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        _controller.seekTo(value.duration);
                      },
                      child: const Text('End'),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildVideoInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Video Information',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Video ID: ${_controller.videoId}'),
                const SizedBox(height: 8),
                const Text('Thumbnail URLs:'),
                const SizedBox(height: 8),
                for (final quality in ThumbnailQuality.values)
                  Builder(
                    builder: (context) {
                      final url = YoutubeHelper.getThumbnailUrl(
                        _controller.videoId,
                        quality: quality,
                      );
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Image.network(
                              url,
                              width: 80,
                              height: 60,
                              fit: BoxFit.cover,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '${quality.name}: $url',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    );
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
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
