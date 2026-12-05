import 'package:flutter/material.dart';
import 'package:my_portfolio/sections/project_sec_widgets.dart/section_title.dart';
import 'package:my_portfolio/sections/project_sec_widgets.dart/arrow_button.dart';
import 'package:my_portfolio/sections/project_sec_widgets.dart/project_data.dart';
import 'package:my_portfolio/sections/project_sec_widgets.dart/project_card.dart';
import 'dart:async';

class ProjectsSection extends StatefulWidget {
  const ProjectsSection({super.key});

  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection> {
  late PageController _pageController;
  late Timer _autoPlayTimer;

  int _currentPage = 0;

  @override
  void initState() {
    super.initState();

    _pageController = PageController(
      viewportFraction: 0.9,
    );

    _startAutoPlay();
  }

  @override
  void dispose() {
    _autoPlayTimer.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoPlay() {
    _autoPlayTimer = Timer.periodic(
      const Duration(seconds: 5),
      (timer) {
        if (!mounted) return;

        final nextPage = (_currentPage + 1) % projects.length;

        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      },
    );
  }

  void _goToPage(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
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

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 100,
        horizontal: 28,
      ),
      color: theme.scaffoldBackgroundColor,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            children: [
              /// SECTION TITLE
              SectionTitle(
                title: "Projects",
                glowColor: neonBlue,
              ),

              const SizedBox(height: 60),

              /// CAROUSEL
              SizedBox(
                height: 320,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: projects.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final project = projects[index];

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ProjectCard(
                        title: project["title"]!,
                        description: project["description"]!,
                        tech: project["tech"]!,
                        link: project["link"]!,
                        neonBlue: neonBlue,
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 40),

              /// DOT INDICATORS
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  projects.length,
                  (index) {
                    final isActive = _currentPage == index;

                    return GestureDetector(
                      onTap: () => _goToPage(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        width: isActive ? 32 : 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: isActive
                              ? neonBlue
                              : neonBlue.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              /// NAVIGATION ARROWS
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ArrowButton(
                    icon: Icons.arrow_back,
                    onTap: _goToPrevious,
                    color: neonBlue,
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