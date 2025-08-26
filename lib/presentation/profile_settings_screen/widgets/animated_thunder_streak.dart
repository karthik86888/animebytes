import 'package:flutter/material.dart';
import 'dart:math';

class AnimatedThunderStreak extends StatefulWidget {
  final int streak;
  const AnimatedThunderStreak({Key? key, required this.streak}) : super(key: key);

  @override
  State<AnimatedThunderStreak> createState() => _AnimatedThunderStreakState();
}

class _AnimatedThunderStreakState extends State<AnimatedThunderStreak> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _flashAnim;
  late Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 3))..forward();
    _flashAnim = Tween<double>(begin: 0.7, end: 0.0).animate(CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.3, curve: Curves.easeOut)));
    _shakeAnim = Tween<double>(begin: 0, end: 16).animate(CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.2, curve: Curves.elasticIn)));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final shake = sin(_controller.value * pi * 8) * (1 - _controller.value) * 16;
        return Container(
          color: Colors.black.withOpacity(_flashAnim.value),
          child: Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Transform.translate(
                  offset: Offset(shake, 0),
                  child: Icon(
                    Icons.flash_on,
                    color: Colors.yellowAccent,
                    size: 140 + 20 * (1 - _controller.value),
                    shadows: [
                      Shadow(blurRadius: 40, color: Colors.yellow, offset: Offset(0, 0)),
                      Shadow(blurRadius: 80, color: Colors.orangeAccent, offset: Offset(0, 0)),
                    ],
                  ),
                ),
                Positioned(
                  bottom: -40,
                  child: Opacity(
                    opacity: 1 - _controller.value,
                    child: Text(
                      "+${widget.streak}",
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.yellowAccent,
                        shadows: [
                          Shadow(blurRadius: 24, color: Colors.yellow, offset: Offset(0, 0)),
                          Shadow(blurRadius: 48, color: Colors.orangeAccent, offset: Offset(0, 0)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
