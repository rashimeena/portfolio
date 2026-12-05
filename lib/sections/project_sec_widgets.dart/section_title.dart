import 'package:flutter/material.dart';

class SectionTitle extends StatelessWidget {
  final String title;
  final Color glowColor;

  const SectionTitle({
    super.key,
    required this.title,
    required this.glowColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 42,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 2,
            shadows: [
              Shadow(
                color: glowColor.withValues(alpha: 0.6),
                blurRadius: 20,
              ),
              Shadow(
                color: glowColor.withValues(alpha: 0.3),
                blurRadius: 40,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 4,
          width: 100,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [glowColor, glowColor.withValues(alpha: 0)],
            ),
            boxShadow: [
              BoxShadow(
                color: glowColor.withValues(alpha: 0.5),
                blurRadius: 15,
              ),
            ],
          ),
        ),
      ],
    );
  }
}