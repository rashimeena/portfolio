import 'dart:async';

import 'package:flutter/material.dart';
import 'package:my_portfolio/sections/project_sec_widgets.dart/arrow_button.dart';
import 'package:my_portfolio/sections/project_sec_widgets.dart/project_card.dart';
import 'package:my_portfolio/sections/project_sec_widgets.dart/project_data.dart';
import 'package:my_portfolio/sections/project_sec_widgets.dart/section_title.dart';

class ProjectsSection extends StatefulWidget {
  const ProjectsSection({super.key});

  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection> {
  PageController? _pageController;
  double? _viewportFraction;
  Timer? _autoPlayTimer;

  int _currentPage = 0;
  bool _isCarouselHovered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final width = MediaQuery.sizeOf(context).width;
    final desiredFraction = width > 960 ? 0.86 : 0.94;

    if (_pageController == null || _viewportFraction != desiredFraction) {
      final oldController = _pageController;
      _viewportFraction = desiredFraction;
      _pageController = PageController(
        initialPage: _currentPage,
        viewportFraction: desiredFraction,
      );
      oldController?.dispose();
    }

    _autoPlayTimer ??= _createAutoPlayTimer();
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController?.dispose();
    super.dispose();
  }

  Timer _createAutoPlayTimer() {
    return Timer.periodic(
      const Duration(seconds: 6),
      (_) {
        if (!mounted || _isCarouselHovered) return;
        final controller = _pageController;
        if (controller == null || !controller.hasClients) return;

        final nextPage = (_currentPage + 1) % projects.length;
        controller.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 550),
          curve: Curves.easeInOutCubic,
        );
      },
    );
  }

  void _goToPage(int page) {
    final controller = _pageController;
    if (controller == null || !controller.hasClients) return;
    controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeInOutCubic,
    );
  }

  void _goToPrevious() {
    final previousPage = (_currentPage - 1 + projects.length) % projects.length;
    _goToPage(previousPage);
  }

  void _goToNext() {
    final nextPage = (_currentPage + 1) % projects.length;
    _goToPage(nextPage);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final neonBlue = theme.colorScheme.primary;
    final neonGreen = theme.colorScheme.secondary;
    final width = MediaQuery.sizeOf(context).width;

    final isDesktop = width > 960;
    final isMobile = width <= 600;
    final cardHeight = isDesktop ? 440.0 : (isMobile ? 510.0 : 470.0);

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 100,
        horizontal: 24,
      ),
      color: theme.scaffoldBackgroundColor,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              SectionTitle(
                title: 'Projects',
                glowColor: neonBlue,
              ),
              const SizedBox(height: 56),

              // Pause auto-advance while hovering so the user can read comfortably.
              MouseRegion(
                onEnter: (_) => _isCarouselHovered = true,
                onExit: (_) => _isCarouselHovered = false,
                child: SizedBox(
                  height: cardHeight,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: projects.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 6 : 14,
                          vertical: 8,
                        ),
                        child: ProjectCard(
                          project: projects[index],
                          neonBlue: neonBlue,
                          neonGreen: neonGreen,
                          isActive: _currentPage == index,
                        ),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Dot indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  projects.length,
                  (index) {
                    final isActive = _currentPage == index;

                    return MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => _goToPage(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 280),
                          margin: const EdgeInsets.symmetric(horizontal: 5),
                          width: isActive ? 32 : 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: isActive
                                ? neonBlue
                                : neonBlue.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(5),
                            boxShadow: isActive
                                ? [
                                    BoxShadow(
                                      color: neonBlue.withValues(alpha: 0.5),
                                      blurRadius: 10,
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              // Navigation arrows + slide index indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ArrowButton(
                    icon: Icons.arrow_back,
                    onTap: _goToPrevious,
                    color: neonBlue,
                  ),
                  const SizedBox(width: 20),
                  Text(
                    '${(_currentPage + 1).toString().padLeft(2, '0')} / ${projects.length.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(width: 20),
                  ArrowButton(
                    icon: Icons.arrow_forward,
                    onTap: _goToNext,
                    color: neonBlue,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
