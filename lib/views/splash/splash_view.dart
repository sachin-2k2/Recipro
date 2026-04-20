import 'package:expense/views/auth/login_view.dart';
import 'package:expense/views/home/home_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:expense/views/auth/verify_email_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_theme.dart';
import '../../repositories/auth_repository.dart';

class SplashView extends ConsumerStatefulWidget {
  const SplashView({super.key});

  @override
  ConsumerState<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends ConsumerState<SplashView> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 4));

    if (!mounted) return;

    final authRepo = ref.read(authRepositoryProvider);
    final user = authRepo.currentUser;

    if (user != null) {
      if (authRepo.isEmailVerified) {
        Navigator.of(
          context,
        ).pushReplacement(MaterialPageRoute(builder: (_) => const HomeView()));
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const VerifyEmailView()),
        );
      }
    } else {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginView()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Spacer(flex: 2),

            // ── Logo ─────────────────────────────────────────
            // Container(
            //   width: 90,
            //   height: 90,
            //   decoration: BoxDecoration(
            //     color: AppTheme.primary,
            //     borderRadius: BorderRadius.circular(24),
            //     boxShadow: [
            //       BoxShadow(
            //         color: AppTheme.primary.withOpacity(0.4),
            //         blurRadius: 24,
            //         offset: const Offset(0, 10),
            //       ),
            //     ],
            //   ),
            //     child: const Icon(
            //       Icons.people_alt_rounded,
            //       color: Colors.white,
            //       size: 44,
            //     ),
            //   )
            //       .animate()
            //       .fadeIn(duration: 600.ms)
            //       .scale(delay: 200.ms),
            Image.asset('assets/images/ic_launcher.png', width: 90, height: 90),
            const SizedBox(height: 28),

            // ── App name ──────────────────────────────────────
            const Text(
                  'Recipro',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                )
                .animate()
                .fadeIn(delay: 400.ms, duration: 600.ms)
                .slideY(begin: 0.2),

            const SizedBox(height: 12),

            // ── Tagline ───────────────────────────────────────
            const Text(
                  'Manage your records\nseamlessly',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: AppTheme.textGrey,
                    height: 1.5,
                  ),
                ) 
                .animate()
                .fadeIn(delay: 600.ms, duration: 600.ms)
                .slideY(begin: 0.2),

            const Spacer(flex: 2),

            // ── Loading indicator ─────────────────────────────
            const CircularProgressIndicator(
              color: AppTheme.primary,
              strokeWidth: 2,
            ).animate().fadeIn(delay: 800.ms),

            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}
