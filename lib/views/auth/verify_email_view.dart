import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_theme.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../widgets/primary_button.dart';
import '../home/home_view.dart';
import 'login_view.dart';

class VerifyEmailView extends ConsumerStatefulWidget {
  const VerifyEmailView({super.key});

  @override
  ConsumerState<VerifyEmailView> createState() => _VerifyEmailViewState();
}

class _VerifyEmailViewState extends ConsumerState<VerifyEmailView> {
  Timer? _timer;
  bool _emailSent = false;

  @override
  void initState() {
    super.initState();
    // send verification email safely after the widget has built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _sendVerification();
    });
    // check every 3 seconds if email is verified
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      _checkVerification();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _sendVerification() async {
    await ref.read(authViewModelProvider.notifier).sendEmailVerification();

    if (mounted) {
      final state = ref.read(authViewModelProvider);
      if (state.status == AuthStatus.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.errorMessage ?? 'Failed to send email'),
            backgroundColor: Colors.red,
          ),
        );
      } else {
        setState(() => _emailSent = true);
      }
    }
  }

  Future<void> _checkVerification() async {
    try {
      // reload Firebase user to get latest status
      await FirebaseAuth.instance.currentUser?.reload();

      final isVerified =
          FirebaseAuth.instance.currentUser?.emailVerified ?? false;

      if (isVerified && mounted) {
        _timer?.cancel();
        Navigator.of(
          context,
        ).pushReplacement(MaterialPageRoute(builder: (_) => const HomeView()));
      }
    } catch (e) {
      debugPrint('Verification check error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authViewModelProvider);
    final vm = ref.read(authViewModelProvider.notifier);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(),

                // icon
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.mark_email_unread_outlined,
                    size: 44,
                    color: AppTheme.primary,
                  ),
                ).animate().fadeIn(duration: 400.ms).scale(),

                const SizedBox(height: 28),

                // title
                const Text(
                  'Verify Your Email',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                ).animate().fadeIn(delay: 200.ms),

                const SizedBox(height: 12),

                // subtitle
                Text(
                  _emailSent
                      ? 'We sent a verification link to your email.\nPlease check your inbox and click the link.'
                      : 'Sending verification email...',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textGrey,
                    height: 1.6,
                  ),
                ).animate().fadeIn(delay: 300.ms),

                const SizedBox(height: 12),

                // checking indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppTheme.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Checking verification...',
                      style: TextStyle(fontSize: 12, color: AppTheme.textGrey),
                    ),
                  ],
                ).animate().fadeIn(delay: 400.ms),

                const Spacer(),

                // resend button
                PrimaryButton(
                  label: 'Resend Verification Email',
                  isLoading: state.isLoading,
                  onPressed: () => _sendVerification(),
                ).animate().fadeIn(delay: 500.ms),

                const SizedBox(height: 16),

                // back to login
                TextButton(
                  onPressed: () async {
                    await vm.signOut();
                    if (context.mounted) {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const LoginView()),
                      );
                    }
                  },
                  child: const Text(
                    'Back to Login',
                    style: TextStyle(color: AppTheme.textGrey, fontSize: 14),
                  ),
                ).animate().fadeIn(delay: 600.ms),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
