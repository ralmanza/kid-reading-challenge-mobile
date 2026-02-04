import 'package:flutter/material.dart';
import '../widgets/animated_top_banner.dart';

class TopBannerService {
  static OverlayEntry? _currentEntry;

  static void show({
    required BuildContext context,
    required String message,
    required Color backgroundColor,
    required IconData icon,
    Duration duration = const Duration(seconds: 3),
  }) {
    _currentEntry?.remove();

    _currentEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: AnimatedTopBanner(
          message: message,
          backgroundColor: backgroundColor,
          icon: icon,
          duration: duration,
        ),
      ),
    );

    Overlay.of(context).insert(_currentEntry!);

    Future.delayed(duration + const Duration(milliseconds: 400), () {
      _currentEntry?.remove();
      _currentEntry = null;
    });
  }
}
