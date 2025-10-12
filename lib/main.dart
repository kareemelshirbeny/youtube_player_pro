import 'package:flutter/material.dart';
import 'package:youtube_player_pro/youtube_player.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YouTube Player Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late YoutubePlayerController _controller;
  final TextEditingController _videoIdController = TextEditingController();

  // Control panel visibility
  bool _showCustomControls = true;
  bool _showProgressBar = true;
  bool _showStatusInfo = true;

  // YouTube native controls settings
  bool _showYouTubeControls = true;
  bool _showYouTubeProgress = true;
  bool _showYouTubeVolume = true;
  bool _showYouTubeSettings = true;
  bool _showYouTubeAnnotations = true;

  // YouTube Elements Control
  bool _hideShareButton = false;
  bool _hideChannelInfo = false;
  bool _hideYouTubeLogo = false;
  bool _hideWatchLater = false;
  bool _hideCards = false;

  // Sample video IDs for testing
  final List<Map<String, String>> _sampleVideos = [
    {'id': 'dQw4w9WgXcQ', 'title': 'Rick Astley - Never Gonna Give You Up'},
    {'id': 'jNQXAC9IVRw', 'title': 'Me at the zoo'},
    {'id': 'kJQP7kiw5Fk', 'title': 'Luis Fonsi - Despacito'},
    {'id': '9bZkp7q19f0', 'title': 'PSY - GANGNAM STYLE'},
  ];

  @override
  void initState() {
    super.initState();
    // Initialize with the default video
    _controller = YoutubePlayerController(
      videoId: 'L3NJkkOC4Ko',
      autoPlay: false,
      showControls: false, // Hide YouTube controls, use custom controls
      mute: false,
      hideShareButton: _hideShareButton,
      hideChannelInfo: _hideChannelInfo,
      hideYouTubeLogo: _hideYouTubeLogo,
      hideWatchLater: _hideWatchLater,
      hideCards: _hideCards,
    );
    _videoIdController.text = 'L3NJkkOC4Ko';
  }

  void _loadVideo(String videoId) {
    final extractedId = YoutubeHelper.extractVideoId(videoId);
    if (extractedId != null) {
      _controller.loadVideoById(extractedId);
      _videoIdController.text = extractedId;
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invalid video ID or URL')));
    }
  }

  void _updateYouTubePlayerSettings() {
    // Update YouTube player with new settings
    _controller.setYouTubeControlOptions(
      showControls: _showYouTubeControls,
      showProgress: _showYouTubeProgress,
      showVolume: _showYouTubeVolume,
      showSettings: _showYouTubeSettings,
      showAnnotations: _showYouTubeAnnotations,
    );
  }

  void _updateYouTubeElementsSettings() {
    _controller.hideShareButton = _hideShareButton;
    _controller.hideChannelInfo = _hideChannelInfo;
    _controller.hideYouTubeLogo = _hideYouTubeLogo;
    _controller.hideWatchLater = _hideWatchLater;
    _controller.hideCards = _hideCards;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('YouTube Player Demo'),
        elevation: 2,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.tune),
            tooltip: 'Customize Controls',
            onSelected: (String value) {
              setState(() {
                switch (value) {
                  case 'toggle_controls':
                    _showCustomControls = !_showCustomControls;
                    break;
                  case 'toggle_progress':
                    _showProgressBar = !_showProgressBar;
                    break;
                  case 'toggle_status':
                    _showStatusInfo = !_showStatusInfo;
                    break;
                  case 'youtube_controls':
                    _showYouTubeControls = !_showYouTubeControls;
                    _updateYouTubePlayerSettings();
                    break;
                  case 'youtube_progress':
                    _showYouTubeProgress = !_showYouTubeProgress;
                    _updateYouTubePlayerSettings();
                    break;
                  case 'youtube_volume':
                    _showYouTubeVolume = !_showYouTubeVolume;
                    _updateYouTubePlayerSettings();
                    break;
                  case 'youtube_settings':
                    _showYouTubeSettings = !_showYouTubeSettings;
                    _updateYouTubePlayerSettings();
                    break;
                  case 'youtube_annotations':
                    _showYouTubeAnnotations = !_showYouTubeAnnotations;
                    _updateYouTubePlayerSettings();
                    break;
                  case 'hide_share':
                    _hideShareButton = !_hideShareButton;
                    _updateYouTubeElementsSettings();
                    break;
                  case 'hide_channel':
                    _hideChannelInfo = !_hideChannelInfo;
                    _updateYouTubeElementsSettings();
                    break;
                  case 'hide_logo':
                    _hideYouTubeLogo = !_hideYouTubeLogo;
                    _updateYouTubeElementsSettings();
                    break;
                  case 'hide_watch_later':
                    _hideWatchLater = !_hideWatchLater;
                    _updateYouTubeElementsSettings();
                    break;
                  case 'hide_cards':
                    _hideCards = !_hideCards;
                    _updateYouTubeElementsSettings();
                    break;
                  case 'reset':
                    _showCustomControls = true;
                    _showProgressBar = true;
                    _showStatusInfo = true;
                    _showYouTubeControls = true;
                    _showYouTubeProgress = true;
                    _showYouTubeVolume = true;
                    _showYouTubeSettings = true;
                    _showYouTubeAnnotations = true;
                    _hideShareButton = false;
                    _hideChannelInfo = false;
                    _hideYouTubeLogo = false;
                    _hideWatchLater = false;
                    _hideCards = false;
                    _updateYouTubePlayerSettings();
                    _updateYouTubeElementsSettings();
                    break;
                }
              });
            },
            itemBuilder: (BuildContext context) => [
              PopupMenuItem<String>(
                value: 'toggle_controls',
                child: Row(
                  children: [
                    Icon(
                      _showCustomControls
                          ? Icons.visibility_off
                          : Icons.visibility,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _showCustomControls ? 'Hide Controls' : 'Show Controls',
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'toggle_progress',
                child: Row(
                  children: [
                    Icon(
                      _showProgressBar
                          ? Icons.visibility_off
                          : Icons.visibility,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _showProgressBar
                          ? 'Hide Progress Bar'
                          : 'Show Progress Bar',
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'toggle_status',
                child: Row(
                  children: [
                    Icon(
                      _showStatusInfo ? Icons.visibility_off : Icons.visibility,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _showStatusInfo ? 'Hide Status Info' : 'Show Status Info',
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem<String>(
                value: 'youtube_controls',
                child: Row(
                  children: [
                    Icon(
                      _showYouTubeControls
                          ? Icons.visibility_off
                          : Icons.visibility,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _showYouTubeControls
                          ? 'Hide YouTube Controls'
                          : 'Show YouTube Controls',
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'youtube_progress',
                child: Row(
                  children: [
                    Icon(
                      _showYouTubeProgress
                          ? Icons.visibility_off
                          : Icons.visibility,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _showYouTubeProgress
                          ? 'Hide YouTube Progress'
                          : 'Show YouTube Progress',
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'youtube_volume',
                child: Row(
                  children: [
                    Icon(
                      _showYouTubeVolume ? Icons.volume_off : Icons.volume_up,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _showYouTubeVolume
                          ? 'Disable YouTube Volume'
                          : 'Enable YouTube Volume',
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'youtube_settings',
                child: Row(
                  children: [
                    Icon(
                      _showYouTubeSettings ? Icons.settings : Icons.settings,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _showYouTubeSettings
                          ? 'Hide YouTube Settings'
                          : 'Show YouTube Settings',
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'youtube_annotations',
                child: Row(
                  children: [
                    Icon(
                      _showYouTubeAnnotations
                          ? Icons.visibility_off
                          : Icons.visibility,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _showYouTubeAnnotations
                          ? 'Hide Annotations'
                          : 'Show Annotations',
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem<String>(
                value: 'hide_share',
                child: Row(
                  children: [
                    Icon(
                      _hideShareButton
                          ? Icons.visibility
                          : Icons.visibility_off,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _hideShareButton
                          ? 'Show Share Button'
                          : 'Hide Share Button',
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'hide_channel',
                child: Row(
                  children: [
                    Icon(
                      _hideChannelInfo
                          ? Icons.visibility
                          : Icons.visibility_off,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _hideChannelInfo
                          ? 'Show Channel Info'
                          : 'Hide Channel Info',
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'hide_logo',
                child: Row(
                  children: [
                    Icon(
                      _hideYouTubeLogo
                          ? Icons.visibility
                          : Icons.visibility_off,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _hideYouTubeLogo
                          ? 'Show YouTube Logo'
                          : 'Hide YouTube Logo',
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'hide_watch_later',
                child: Row(
                  children: [
                    Icon(
                      _hideWatchLater ? Icons.visibility : Icons.visibility_off,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _hideWatchLater ? 'Show Watch Later' : 'Hide Watch Later',
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'hide_cards',
                child: Row(
                  children: [
                    Icon(
                      _hideCards ? Icons.visibility : Icons.visibility_off,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(_hideCards ? 'Show Cards' : 'Hide Cards'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'reset',
                child: Row(
                  children: [
                    Icon(Icons.refresh, size: 20),
                    SizedBox(width: 8),
                    Text('Reset to Default'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // YouTube Player
            YoutubePlayer(
              controller: _controller,
              aspectRatio: 16 / 9,
              enableFullscreen: true,
              backgroundColor: Colors.black,
              loadingWidget: const Center(
                child: CircularProgressIndicator(color: Colors.red),
              ),
              errorWidget: (error) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error: $error',
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

            // Controls Information Card
            _buildControlsInfoCard(),

            // Custom Player Controls (Conditional)
            if (_showCustomControls) _buildCustomPlayerControls(),

            // YouTube Settings Status
            _buildYouTubeSettingsStatus(),

            // Video ID Input
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Load a Video',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _videoIdController,
                          decoration: const InputDecoration(
                            hintText: 'Enter video ID or URL',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => _loadVideo(_videoIdController.text),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                        child: const Text('Load'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Sample Videos List
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sample Videos',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ..._sampleVideos.map(
                    (video) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Image.network(
                            YoutubeHelper.getThumbnailUrl(
                              video['id']!,
                              quality: ThumbnailQuality.medium,
                            ),
                            width: 80,
                            height: 60,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(
                          video['title']!,
                          style: const TextStyle(fontSize: 14),
                        ),
                        subtitle: Text(
                          video['id']!,
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: const Icon(Icons.play_circle_outline),
                        onTap: () => _loadVideo(video['id']!),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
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

  Widget _buildCustomPlayerControls() {
    return ValueListenableBuilder(
      valueListenable: _controller,
      builder: (context, value, child) {
        return Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.grey[100]!, Colors.grey[200]!],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Progress Bar (Conditional)
                if (_showProgressBar) ...[
                  _buildProgressBar(value),
                  const SizedBox(height: 16),
                ],

                // Control Buttons
                _buildControlButtons(value),

                // Status Info (Conditional)
                if (_showStatusInfo) ...[
                  const SizedBox(height: 16),
                  _buildStatusInfo(value),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressBar(dynamic value) {
    final progress = value.duration.inSeconds > 0
        ? value.position.inSeconds / value.duration.inSeconds
        : 0.0;

    return Column(
      children: [
        // Time Labels
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _formatDuration(value.position),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
            Text(
              _formatDuration(value.duration),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Progress Slider
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: Colors.red[600],
            inactiveTrackColor: Colors.grey[300],
            thumbColor: Colors.red[600],
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            trackHeight: 4,
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
          ),
          child: Slider(
            value: progress.clamp(0.0, 1.0),
            onChanged: (double newProgress) {
              final newPosition = Duration(
                seconds: (newProgress * value.duration.inSeconds).round(),
              );
              _controller.seekTo(newPosition);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildControlButtons(dynamic value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Rewind 10s
        _buildControlButton(
          icon: Icons.replay_10,
          label: '10s',
          onPressed: () {
            final newPosition = value.position - const Duration(seconds: 10);
            _controller.seekTo(
              newPosition.isNegative ? Duration.zero : newPosition,
            );
          },
          color: Colors.blue[600]!,
        ),

        // Previous/Stop
        _buildControlButton(
          icon: Icons.stop,
          label: 'Stop',
          onPressed: () => _controller.stop(),
          color: Colors.orange[600]!,
        ),

        // Play/Pause (Main Button)
        _buildMainControlButton(
          isPlaying: value.isPlaying,
          onPressed: () {
            if (value.isPlaying) {
              _controller.pause();
            } else {
              _controller.play();
            }
          },
        ),

        // Skip 10s
        _buildControlButton(
          icon: Icons.forward_10,
          label: '10s',
          onPressed: () {
            final newPosition = value.position + const Duration(seconds: 10);
            _controller.seekTo(newPosition);
          },
          color: Colors.green[600]!,
        ),

        // Volume/Mute
        _buildControlButton(
          icon: value.volume > 0 ? Icons.volume_up : Icons.volume_off,
          label: 'Sound',
          onPressed: () {
            if (value.volume > 0) {
              _controller.setVolume(0);
            } else {
              _controller.setVolume(100);
            }
          },
          color: Colors.purple[600]!,
        ),

        // Fullscreen
        _buildControlButton(
          icon: Icons.fullscreen,
          label: 'Full',
          onPressed: () {
            _controller.enterFullscreen();
          },
          color: Colors.indigo[600]!,
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(icon, color: Colors.white),
            onPressed: onPressed,
            iconSize: 24,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildMainControlButton({
    required bool isPlaying,
    required VoidCallback onPressed,
  }) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.red[600]!, Colors.red[800]!],
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.red.withValues(alpha: 0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(
              isPlaying ? Icons.pause : Icons.play_arrow,
              color: Colors.white,
              size: 32,
            ),
            onPressed: onPressed,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          isPlaying ? 'Pause' : 'Play',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Colors.grey[700],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusInfo(dynamic value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatusItem(
            icon: _getStatusIcon(value.playerState),
            label: 'Status',
            value: _getPlayerStateName(value.playerState).toUpperCase(),
          ),
          Container(width: 1, height: 20, color: Colors.grey[300]),
          _buildStatusItem(
            icon: Icons.timer,
            label: 'Duration',
            value: _formatDuration(value.duration),
          ),
          Container(width: 1, height: 20, color: Colors.grey[300]),
          _buildStatusItem(
            icon: Icons.downloading,
            label: 'Buffer',
            value: value.isBuffering ? 'Yes' : 'No',
          ),
        ],
      ),
    );
  }

  Widget _buildStatusItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildControlsInfoCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[50]!, Colors.purple[50]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.blue[700]),
              const SizedBox(width: 8),
              Text(
                'Custom Player Controls',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[900],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _controller.showControls
                          ? '🎬 YouTube Controls Active'
                          : '🎨 Custom Controls Active',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.purple[900],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _controller.showControls
                          ? 'Using YouTube\'s native controls'
                          : 'Auto-hide after 3 seconds • Tap to show',
                      style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                    ),
                  ],
                ),
              ),
              Switch(
                value: !_controller.showControls,
                onChanged: (value) {
                  setState(() {
                    _controller.showControls = !value;
                  });
                },
                activeColor: Colors.purple[600],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  size: 16,
                  color: Colors.amber[700],
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Toggle switch to compare YouTube vs Custom controls',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[800],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getStatusIcon(dynamic playerState) {
    switch (playerState) {
      case PlayerState.playing:
        return Icons.play_circle_filled;
      case PlayerState.paused:
        return Icons.pause_circle_filled;
      case PlayerState.buffering:
        return Icons.downloading;
      case PlayerState.ended:
        return Icons.stop_circle;
      default:
        return Icons.radio_button_unchecked;
    }
  }

  String _getPlayerStateName(dynamic playerState) {
    switch (playerState) {
      case PlayerState.unstarted:
        return 'unstarted';
      case PlayerState.ended:
        return 'ended';
      case PlayerState.playing:
        return 'playing';
      case PlayerState.paused:
        return 'paused';
      case PlayerState.buffering:
        return 'buffering';
      case PlayerState.cued:
        return 'cued';
      default:
        return 'unknown';
    }
  }

  Widget _buildYouTubeSettingsStatus() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.youtube_searched_for,
                color: Colors.blue[700],
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'YouTube Player Settings',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _buildSettingChip('Controls', _showYouTubeControls, Colors.green),
              _buildSettingChip(
                'Progress',
                _showYouTubeProgress,
                Colors.orange,
              ),
              _buildSettingChip('Volume', _showYouTubeVolume, Colors.purple),
              _buildSettingChip('Settings', _showYouTubeSettings, Colors.blue),
              _buildSettingChip(
                'Annotations',
                _showYouTubeAnnotations,
                Colors.red,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingChip(String label, bool isEnabled, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isEnabled ? color.withValues(alpha: 0.2) : Colors.grey[300],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isEnabled ? color : Colors.grey[400]!,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isEnabled ? Icons.check_circle : Icons.cancel,
            size: 14,
            color: isEnabled ? color : Colors.grey[600],
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isEnabled ? color : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _videoIdController.dispose();
    super.dispose();
  }
}
