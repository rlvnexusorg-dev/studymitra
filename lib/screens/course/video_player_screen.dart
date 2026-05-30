import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String courseId;
  final String lectureId;
  final String videoUrl;
  final String lectureTitle;

  const VideoPlayerScreen({
    super.key,
    required this.courseId,
    required this.lectureId,
    required this.videoUrl,
    required this.lectureTitle,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen>
    with SingleTickerProviderStateMixin {
  YoutubePlayerController? _controller;
  bool _isPlayerReady = false;
  bool _isFullScreen = false;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  static const Color _accent = Color(0xFF6C63FF);
  static const Color _bg = Color(0xFF0E0E14);
  static const Color _surface = Color(0xFF1A1A24);
  static const Color _cardBg = Color(0xFF22222E);

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();

    final videoId = YoutubePlayer.convertUrlToId(widget.videoUrl);
    if (videoId != null) {
      _controller = YoutubePlayerController(
        initialVideoId: videoId,
        flags: const YoutubePlayerFlags(
          autoPlay: true,
          mute: false,
          enableCaption: false,
        ),
      )..addListener(_onControllerUpdate);
    }
  }

  void _onControllerUpdate() {
    if (!mounted) return;
    final isFullScreen = _controller?.value.isFullScreen ?? false;
    if (isFullScreen != _isFullScreen) {
      setState(() => _isFullScreen = isFullScreen);
      if (isFullScreen) {
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      } else {
        SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      }
    }
    if (_controller!.value.isReady && !_isPlayerReady) {
      setState(() => _isPlayerReady = true);
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_onControllerUpdate);
    _controller?.dispose();
    _animController.dispose();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayerBuilder(
      onExitFullScreen: () {
        SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
        setState(() => _isFullScreen = false);
      },
      onEnterFullScreen: () {
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
        setState(() => _isFullScreen = true);
      },
      player: _buildYoutubePlayer(),
      builder: (context, player) {
        return Scaffold(
          backgroundColor: _bg,
          body: SafeArea(
            top: !_isFullScreen,
            bottom: !_isFullScreen,
            child: Column(
              children: [
                // Video Player
                _buildPlayerContainer(player),

                // Below player (hidden in fullscreen)
                if (!_isFullScreen)
                  Expanded(
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: _buildContent(),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  YoutubePlayer _buildYoutubePlayer() {
    return YoutubePlayer(
      controller: _controller!,
      showVideoProgressIndicator: true,
      progressIndicatorColor: _accent,
      progressColors: const ProgressBarColors(
        playedColor: _accent,
        handleColor: Color(0xFF9F97FF),
        bufferedColor: Color(0x556C63FF),
        backgroundColor: Color(0x33FFFFFF),
      ),
      onReady: () {
        if (mounted) setState(() => _isPlayerReady = true);
      },
      bottomActions: [
        CurrentPosition(),
        ProgressBar(isExpanded: true, colors: const ProgressBarColors(
          playedColor: _accent,
          handleColor: Color(0xFF9F97FF),
        )),
        RemainingDuration(),
        const PlaybackSpeedButton(),
        FullScreenButton(),
      ],
    );
  }

  Widget _buildPlayerContainer(Widget player) {
    if (_controller == null) {
      return Container(
        height: 220,
        color: Colors.black,
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.videocam_off_rounded, color: Colors.white38, size: 48),
              SizedBox(height: 8),
              Text('Invalid Video URL',
                  style: TextStyle(color: Colors.white38, fontSize: 14)),
            ],
          ),
        ),
      );
    }
    return Container(
      color: Colors.black,
      child: player,
    );
  }

  Widget _buildContent() {
    return Container(
      color: _bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            decoration: const BoxDecoration(
              color: _surface,
              border: Border(
                bottom: BorderSide(color: Color(0xFF2E2E3E), width: 1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back + Title row
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E2E3E),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: Colors.white, size: 16),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.lectureTitle,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Status bar
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _accent.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: _accent.withOpacity(0.3), width: 0.5),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: _accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Now Playing',
                            style: TextStyle(
                                color: _accent,
                                fontSize: 11,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Up Next Label
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: [
                const Icon(Icons.queue_play_next_rounded,
                    color: Color(0xFF9F97FF), size: 18),
                const SizedBox(width: 8),
                const Text(
                  'Up Next',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white70,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          // Lecture List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('courses')
                  .doc(widget.courseId)
                  .collection('lectures')
                  .orderBy('order')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: _accent,
                      strokeWidth: 2,
                    ),
                  );
                }

                final lectures = snapshot.data!.docs;

                return ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  itemCount: lectures.length,
                  itemBuilder: (context, index) {
                    final lecture = lectures[index];
                    final data = lecture.data() as Map<String, dynamic>;
                    final isCurrent = lecture.id == widget.lectureId;

                    return _buildLectureCard(
                      context,
                      data,
                      isCurrent,
                      index + 1,
                      () {
                        if (!isCurrent) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => VideoPlayerScreen(
                                courseId: widget.courseId,
                                lectureId: lecture.id,
                                videoUrl: data['videoUrl'] ?? '',
                                lectureTitle: data['title'] ?? '',
                              ),
                            ),
                          );
                        }
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLectureCard(
    BuildContext context,
    Map<String, dynamic> data,
    bool isCurrent,
    int index,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          color: isCurrent ? const Color(0xFF1E1B3A) : _cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isCurrent
                ? _accent.withOpacity(0.5)
                : const Color(0xFF2E2E3E),
            width: isCurrent ? 1 : 0.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Index / Play icon
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: isCurrent
                      ? _accent
                      : const Color(0xFF2E2E3E),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: isCurrent
                      ? const Icon(Icons.pause_rounded,
                          color: Colors.white, size: 22)
                      : Text(
                          '$index',
                          style: const TextStyle(
                            color: Colors.white54,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                ),
              ),

              const SizedBox(width: 12),

              // Title + Duration
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data['title'] ?? 'Untitled',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isCurrent ? Colors.white : Colors.white70,
                        letterSpacing: -0.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if ((data['duration'] ?? '').isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 11,
                            color: isCurrent
                                ? _accent.withOpacity(0.8)
                                : Colors.white38,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            data['duration'],
                            style: TextStyle(
                              fontSize: 11,
                              color: isCurrent
                                  ? _accent.withOpacity(0.8)
                                  : Colors.white38,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              // Arrow
              Icon(
                isCurrent
                    ? Icons.radio_button_checked_rounded
                    : Icons.play_circle_outline_rounded,
                color: isCurrent ? _accent : Colors.white24,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}