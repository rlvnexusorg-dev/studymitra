import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:studymitra/models/short_model.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ShortsPlayerScreen extends StatefulWidget {
  final List<ShortModel> shorts;
  final int initialIndex;

  const ShortsPlayerScreen({
    super.key,
    required this.shorts,
    required this.initialIndex,
  });

  @override
  State<ShortsPlayerScreen> createState() => _ShortsPlayerScreenState();
}

class _ShortsPlayerScreenState extends State<ShortsPlayerScreen> {
  late PageController _pageController;
  late VideoPlayerController _videoPlayerController;
  int _currentIndex = 0;
  bool _isPlaying = true;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
    _initializePlayer(_currentIndex);
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _initializePlayer(int index) {
    _videoPlayerController = VideoPlayerController.network(widget.shorts[index].videoUrl)
      ..initialize().then((_) {
        setState(() {});
        _videoPlayerController.play();
        _incrementViewCount(widget.shorts[index].id);
      });

    _videoPlayerController.setLooping(true);
  }

  void _incrementViewCount(String shortId) {
    FirebaseFirestore.instance.collection('shorts').doc(shortId).update({
      'viewCount': FieldValue.increment(1),
    });
  }

  void _onPageChanged(int index) {
    _videoPlayerController.dispose();
    setState(() {
      _currentIndex = index;
      _isPlaying = true;
    });
    _initializePlayer(index);
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _videoPlayerController.play();
      } else {
        _videoPlayerController.pause();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        itemCount: widget.shorts.length,
        onPageChanged: _onPageChanged,
        itemBuilder: (context, index) {
          final short = widget.shorts[index];
          return Stack(
            fit: StackFit.expand,
            children: [
              _videoPlayerController.value.isInitialized
                  ? GestureDetector(
                onTap: _togglePlayPause,
                child: AspectRatio(
                  aspectRatio: _videoPlayerController.value.aspectRatio,
                  child: VideoPlayer(_videoPlayerController),
                ),
              )
                  : const Center(child: CircularProgressIndicator()),
              if (!_isPlaying)
                const Center(
                  child: Icon(
                    Icons.play_arrow,
                    color: Colors.white,
                    size: 80,
                  ),
                ),
              Positioned(
                bottom: 20,
                right: 20,
                child: Column(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.share, color: Colors.white, size: 30),
                      onPressed: () {
                        Share.share(
                          'Check out this video: ${short.title}\n${short.videoUrl}',
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    Text(
                      short.viewCount.toString(),
                      style: const TextStyle(color: Colors.white),
                    ),
                    const Text(
                      'views',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: 20,
                left: 20,
                right: 80,
                child: Text(
                  short.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
