import 'package:districtbuzz/logs/navigation_bar.dart';
import 'package:flutter/material.dart';

class SuccessScreen extends StatefulWidget {
  const SuccessScreen({super.key});

  @override
  State<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends State<SuccessScreen>
    with TickerProviderStateMixin {
  late AnimationController _iconController;
  late AnimationController _textController;
  late AnimationController _buttonController;

  @override
  void initState() {
    super.initState();

    // Circle + Check Icon Animation
    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();

    // Text Animation
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    Future.delayed(const Duration(milliseconds: 400), () {
      _textController.forward();
    });

    // Button Animation
    _buttonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
      lowerBound: 0.8,
      upperBound: 1.0,
    );

    Future.delayed(const Duration(milliseconds: 800), () {
      _buttonController.forward();
    });
  }

  @override
  void dispose() {
    _iconController.dispose();
    _textController.dispose();
    _buttonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: size.width * 0.08),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated Circle + Check
              ScaleTransition(
                scale: CurvedAnimation(
                  parent: _iconController,
                  curve: Curves.elasticOut,
                ),
                child: FadeTransition(
                  opacity: _iconController,
                  child: Container(
                    width: size.width * 0.3,
                    height: size.width * 0.3,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF6600),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check,
                      color: Colors.white,
                      size: size.width * 0.15,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Animated Title
              FadeTransition(
                opacity: _textController,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.3),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: _textController,
                    curve: Curves.easeOut,
                  )),
                  child: Text(
                    "Thank You for Contacting!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: size.width * 0.055,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Animated Subtitle
              FadeTransition(
                opacity: _textController,
                child: Text(
                  "Our team will contact you Soon",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: size.width * 0.04,
                    color: Colors.grey,
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Go to Home Button (Bounce)
              ScaleTransition(
                scale: CurvedAnimation(
                  parent: _buttonController,
                  curve: Curves.elasticOut,
                ),
                child: GestureDetector(
                  onTap: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const CustomBottomNav()),
                          (route) => false,
                    );
                  },
                  child: Text(
                    "Go To Home",
                    style: TextStyle(
                      fontSize: size.width * 0.045,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFFF6600),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
