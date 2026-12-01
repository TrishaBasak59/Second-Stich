import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/ss_buttons.dart';
import '../../../core/widgets/ss_cards.dart';
import '../../authentication/presentation/auth_controller.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.image,
    required this.title,
    required this.subtitle,
  });

  final String image;
  final String title;
  final String subtitle;
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  static const _slides = [
    _OnboardingSlide(
      image: 'assets/images/onboarding_1.jpg',
      title: 'A better life for\nthe clothes you love.',
      subtitle: 'Repair what you own. Discover something new. Make every piece count.',
    ),
    _OnboardingSlide(
      image: 'assets/images/onboarding_2.jpg',
      title: 'Artisan mending,\nright to your door.',
      subtitle: 'Book bespoke alterations, zip fixes, and invisible re-weaving across Dhaka.',
    ),
    _OnboardingSlide(
      image: 'assets/images/onboarding_3.jpg',
      title: 'Curated looks for\nevery occasion.',
      subtitle: 'Rent tailored suiting and eveningwear with atelier dry-cleaning included.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishAndGo(String route) async {
    await ref.read(authControllerProvider.notifier).completeOnboarding();
    if (mounted) context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_currentPage];

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('secondstitch', style: AppTypography.brandWordmark(size: 18)),
                  TextButton(
                    onPressed: () => _finishAndGo('/login'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.secondaryText,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    ),
                    child: Text('Skip', style: AppTypography.caption(size: 12.5)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemBuilder: (_, index) {
                    return SsImage(
                      imagePath: _slides[index].image,
                      borderRadius: 22,
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),
              Text(
                slide.title,
                style: AppTypography.editorialDisplay(size: 31),
              ),
              const SizedBox(height: 8),
              Text(
                slide.subtitle,
                style: AppTypography.caption(size: 13),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ...List.generate(_slides.length, (i) {
                    final active = i == _currentPage;
                    return Container(
                      width: active ? 10 : 7,
                      height: active ? 10 : 7,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: active ? AppColors.primaryText : AppColors.accent.withValues(alpha: 0.45),
                      ),
                    );
                  }),
                  const SizedBox(width: 8),
                  Text(
                    '0${_currentPage + 1} / 0${_slides.length}',
                    style: AppTypography.caption(size: 11),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SsPrimaryButton(
                label: _currentPage < _slides.length - 1 ? 'Continue' : 'Create account',
                onPressed: () {
                  if (_currentPage < _slides.length - 1) {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                    );
                  } else {
                    _finishAndGo('/register');
                  }
                },
              ),
              const SizedBox(height: 12),
              SsSecondaryButton(
                label: 'I already have an account',
                onPressed: () => _finishAndGo('/login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
