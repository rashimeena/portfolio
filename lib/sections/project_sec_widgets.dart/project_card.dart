import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ProjectCard extends StatelessWidget {
  final String title;
  final String description;
  final String tech;
  final String link;
  final Color neonBlue;

  const ProjectCard({
    super.key,
    required this.title,
    required this.description,
    required this.tech,
    required this.link,
    required this.neonBlue,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [
                neonBlue.withValues(alpha: 0.20),
                neonBlue.withValues(alpha: 0.02),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: neonBlue.withValues(alpha: 0.3),
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),

              Text(
                description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: Color(0xFFB0BEC5),
                ),
              ),

              const SizedBox(height: 16),

              Text(
                'Tech: $tech',
                style: TextStyle(
                  fontSize: 13,
                  color: neonBlue.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 20),

              if (link.isNotEmpty)
                GestureDetector(
                  onTap: () => _launchURL(link),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.link, color: neonBlue, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        "View Project",
                        style: TextStyle(
                          color: neonBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}