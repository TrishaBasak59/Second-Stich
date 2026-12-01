import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/ss_buttons.dart';
import '../../../core/widgets/ss_cards.dart';
import '../../authentication/presentation/auth_controller.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await ref.read(authControllerProvider.notifier).initialize();
    if (!mounted) return;
    final auth = ref.read(authControllerProvider);
    if (auth.isAuthenticated) {
      context.go('/home');
      return;
    }
    setState(() => _checking = false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('secondstitch', style: AppTypography.brandWordmark(size: 30)),
              const SizedBox(height: 4),
              Text('GIVE YOUR CLOTHES A SECOND LIFE', style: AppTypography.brandTagline(size: 9.5)),
              const SizedBox(height: 16),
              const Expanded(
                child: SizedBox(
                  width: double.infinity,
                  child: SsImage(
                    imagePath: 'assets/images/hero_editorial.jpg',
                    borderRadius: 24,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Wear it longer.\nLove it again.',
                style: AppTypography.editorialDisplay(size: 32),
              ),
              const SizedBox(height: 8),
              Text(
                'A more thoughtful way to care for your wardrobe.',
                style: AppTypography.caption(size: 12.5),
              ),
              const SizedBox(height: 18),
              if (_checking)
                const SizedBox(
                  height: 52,
                  child: Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primaryText,
                      ),
                    ),
                  ),
                )
              else
                SsPrimaryButton(
                  label: 'Get started',
                  onPressed: () {
                    if (auth.hasSeenOnboarding) {
                      context.go('/login');
                    } else {
                      context.go('/onboarding');
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
