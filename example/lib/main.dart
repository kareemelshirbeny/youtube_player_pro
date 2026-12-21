import 'package:flutter/material.dart';
import 'package:youtube_player_pro/youtube_player.dart';

void main() => runApp(const ExampleApp());

/// Example app for youtube_player_pro.
class ExampleApp extends StatelessWidget {
  /// Creates the app.
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YouTube Player Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.red, useMaterial3: true),
      home: const PlayerPage(),
    );
  }
}

/// Page with a player, its controls and its state.
class PlayerPage extends StatefulWidget {
  /// Creates the page.
  const PlayerPage({super.key});

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  static const _samples = <String, String>{
    'L3NJkkOC4Ko': 'Flutter sample',
    'dQw4w9WgXcQ': 'Never Gonna Give You Up',
    'jNQXAC9IVRw': 'Me at the zoo',
    'aqz-KE-bpKQ': 'Big Buck Bunny',
  };

  late final YoutubePlayerController _controller = YoutubePlayerController(
    videoId: _samples.keys.first,
  );
  final _urlController = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    _urlController.dispose();
    super.dispose();
  }

  void _load(String input) {
    final id = YoutubeHelper.extractVideoId(input);
    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Not a YouTube link or video ID')),
      );
      return;
    }
    _controller.loadVideoById(id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('YouTube Player Pro')),
      body: ListView(
        children: [
          YoutubePlayer(controller: _controller),
          ValueListenableBuilder<YoutubePlayerValue>(
            valueListenable: _controller,
            builder: (context, value, _) => _Controls(
              controller: _controller,
              value: value,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _urlController,
              decoration: InputDecoration(
                labelText: 'YouTube link or video ID',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.play_arrow),
                  onPressed: () => _load(_urlController.text),
                ),
              ),
              onSubmitted: _load,
            ),
          ),
          for (final entry in _samples.entries)
            ListTile(
              leading: Image.network(
                YoutubeHelper.getThumbnailUrl(
                  entry.key,
                  quality: ThumbnailQuality.medium,
                ),
                width: 96,
                fit: BoxFit.cover,
              ),
              title: Text(entry.value),
              subtitle: Text(entry.key),
              onTap: () => _load(entry.key),
            ),
        ],
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.controller, required this.value});

  final YoutubePlayerController controller;
  final YoutubePlayerValue value;

  String _format(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return d.inHours > 0
        ? '${d.inHours}:$minutes:$seconds'
        : '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final total = value.duration.inMilliseconds.toDouble();
    final current = value.position.inMilliseconds
        .clamp(0, total > 0 ? total : 0)
        .toDouble();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        children: [
          Slider(
            max: total > 0 ? total : 1,
            value: total > 0 ? current : 0,
            onChanged: total > 0
                ? (ms) => controller.seekTo(Duration(milliseconds: ms.round()))
                : null,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${_format(value.position)} / ${_format(value.duration)}'),
              Text(
                'State: ${value.playerState.name}'
                '${value.isBuffering ? ' (buffering)' : ''}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                tooltip: 'Back 10 s',
                icon: const Icon(Icons.replay_10),
                onPressed: () => controller
                    .seekTo(value.position - const Duration(seconds: 10)),
              ),
              IconButton.filled(
                tooltip: value.isPlaying ? 'Pause' : 'Play',
                icon: Icon(value.isPlaying ? Icons.pause : Icons.play_arrow),
                onPressed: value.isPlaying ? controller.pause : controller.play,
              ),
              IconButton(
                tooltip: 'Forward 10 s',
                icon: const Icon(Icons.forward_10),
                onPressed: () => controller
                    .seekTo(value.position + const Duration(seconds: 10)),
              ),
              IconButton(
                tooltip: value.volume == 0 ? 'Unmute' : 'Mute',
                icon: Icon(
                    value.volume == 0 ? Icons.volume_off : Icons.volume_up),
                onPressed: () =>
                    controller.setVolume(value.volume == 0 ? 100 : 0),
              ),
              IconButton(
                tooltip: 'YouTube controls on/off',
                icon: const Icon(Icons.tune),
                onPressed: controller.toggleYouTubeControls,
              ),
              IconButton(
                tooltip: 'Fullscreen',
                icon: const Icon(Icons.fullscreen),
                onPressed: controller.enterFullscreen,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
