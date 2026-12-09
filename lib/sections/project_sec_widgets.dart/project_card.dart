import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'project_data.dart';

class ProjectCard extends StatefulWidget {
  final ProjectItem project;
  final Color neonBlue;
  final Color neonGreen;
  final bool isActive;

  const ProjectCard({
    super.key,
    required this.project,
    required this.neonBlue,
    required this.neonGreen,
    this.isActive = true,
  });

  @override
  State<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard> {
  bool _isHovered = false;
  bool _isLinkHovered = false;

  @override
  Widget build(BuildContext context) {
    final project = widget.project;
    final neonBlue = widget.neonBlue;
    final neonGreen = widget.neonGreen;
    final hasLink = project.link.isNotEmpty;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: neonBlue.withValues(
                alpha: _isHovered ? 0.28 : (widget.isActive ? 0.14 : 0.06),
              ),
              blurRadius: _isHovered ? 32 : 20,
              spreadRadius: _isHovered ? 2 : 0,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < 600;

                return Container(
                  padding: EdgeInsets.all(isCompact ? 22 : 36),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF131C38).withValues(alpha: 0.94),
                        const Color(0xFF0E152B).withValues(alpha: 0.92),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(
                      color: neonBlue.withValues(
                        alpha: _isHovered
                            ? 0.72
                            : (widget.isActive ? 0.38 : 0.2),
                      ),
                      width: _isHovered ? 1.8 : 1.4,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Title + Subtitle badge + Desktop link button
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  project.title,
                                  style: TextStyle(
                                    fontSize: isCompact ? 21 : 26,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: neonGreen.withValues(alpha: 0.10),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: neonGreen.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Text(
                                    project.subtitle,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: neonGreen,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!isCompact && hasLink) ...[
                            const SizedBox(width: 16),
                            _buildLinkButton(
                              label: project.linkLabel,
                              url: project.link,
                              accent: neonBlue,
                            ),
                          ],
                        ],
                      ),

                      SizedBox(height: isCompact ? 16 : 20),

                      // Description & Resume highlights (scrollable fallback for small screens)
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                project.description,
                                style: TextStyle(
                                  fontSize: isCompact ? 14 : 15.5,
                                  height: 1.55,
                                  color: const Color(0xFFD5DEE5),
                                ),
                              ),
                              if (project.highlights.isNotEmpty) ...[
                                SizedBox(height: isCompact ? 12 : 16),
                                ...project.highlights.map(
                                  (point) => Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(top: 7),
                                          child: Container(
                                            width: 6,
                                            height: 6,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: neonBlue,
                                              boxShadow: [
                                                BoxShadow(
                                                  color: neonBlue.withValues(
                                                    alpha: 0.55,
                                                  ),
                                                  blurRadius: 6,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            point,
                                            style: TextStyle(
                                              fontSize: isCompact ? 13 : 14,
                                              height: 1.5,
                                              color: const Color(0xFFB0BEC5),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Tech stack pills
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: project.techStack
                            .map(
                              (tech) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: neonBlue.withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: neonBlue.withValues(alpha: 0.30),
                                  ),
                                ),
                                child: Text(
                                  tech,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                    color: neonBlue.withValues(alpha: 0.95),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),

                      if (isCompact && hasLink) ...[
                        const SizedBox(height: 16),
                        _buildLinkButton(
                          label: project.linkLabel,
                          url: project.link,
                          accent: neonBlue,
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLinkButton({
    required String label,
    required String url,
    required Color accent,
  }) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isLinkHovered = true),
      onExit: (_) => setState(() => _isLinkHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _launchURL(url),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: _isLinkHovered ? 0.22 : 0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: accent.withValues(alpha: _isLinkHovered ? 0.85 : 0.45),
              width: 1.4,
            ),
            boxShadow: _isLinkHovered
                ? [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.35),
                      blurRadius: 14,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: accent,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.open_in_new_rounded, color: accent, size: 16),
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
