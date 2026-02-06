import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class ConfettiOverlay extends StatelessWidget {
  const ConfettiOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Lottie.asset(
          'assets/animations/confetti.json',
          repeat: false,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
