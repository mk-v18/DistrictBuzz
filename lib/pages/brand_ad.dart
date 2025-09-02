import 'dart:async';
import 'package:districtbuzz/logs/wrapper.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class BrandAdScreen extends StatefulWidget {
  const BrandAdScreen({super.key});

  @override
  State<BrandAdScreen> createState() => _BrandAdScreenState();
}

class _BrandAdScreenState extends State<BrandAdScreen> {
  VideoPlayerController? _controller;
  bool isVideoLoaded = false;
  bool showSkipButton = false;
  Timer? _skipTimer;

  @override
  void initState() {
    super.initState();
    _playVideo();
  }

  void _playVideo() {
    _controller = VideoPlayerController.asset("assets/videos/video1.mp4")
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() {
          isVideoLoaded = true;
        });
        _controller!.play();

        // Listen for completion
        _controller!.addListener(() {
          if (_controller!.value.position >=
              _controller!.value.duration -
                  const Duration(milliseconds: 500) &&
              mounted) {
            _onVideoCompleted();
          }
        });
      }).catchError((_) {
        setState(() {
          isVideoLoaded = false;
          showSkipButton = true;
        });
      });

    // Show skip after 10 seconds
    _skipTimer?.cancel();
    _skipTimer = Timer(const Duration(seconds: 10), () {
      if (mounted) {
        setState(() {
          showSkipButton = true;
        });
      }
    });
  }

  void _onVideoCompleted() {
    _goToHome();
  }

  void _goToHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const Wrapper()),
    );
  }

  void _skipVideo() {
    _goToHome();
  }

  @override
  void dispose() {
    _controller?.dispose();
    _skipTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          if (isVideoLoaded && _controller != null)
            Center(
              child: AspectRatio(
                aspectRatio: _controller!.value.aspectRatio,
                child: VideoPlayer(_controller!),
              ),
            )
          else
            const Center(child: CircularProgressIndicator()),

          if (showSkipButton)
            Positioned(
              bottom: 30,
              right: 20,
              child: ElevatedButton(
                onPressed: _skipVideo,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  "Skip",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
