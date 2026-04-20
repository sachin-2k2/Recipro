import 'package:expense/core/app_theme.dart';
import 'package:expense/repositories/auth_repository.dart';
import 'package:expense/viewmodels/auth_viewmodel.dart';
import 'package:expense/views/auth/verify_email_view.dart';
import 'package:expense/views/home/home_view.dart';
import 'package:expense/widgets/custom_text_field_.dart';
import 'package:expense/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LoginView extends ConsumerStatefulWidget {
  const LoginView({super.key});

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView> {
  final _formkey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSignUp = false;
  bool _obsecurePassword = true;

  @override
  void dispose() {
    // TODO: implement dispose
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authViewModelProvider);
    final vm = ref.read(authViewModelProvider.notifier);

    //navigate to home on success
    ref.listen(authViewModelProvider, (_, next) {
      if (next.status == AuthStatus.success) {
        if (_isSignUp) {
          // go to email verification screen after signup
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const VerifyEmailView()),
          );
        } else {
          // go to home after login ONLY if verified
          final isVerified = ref.read(authRepositoryProvider).isEmailVerified;

          if (isVerified) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const HomeView()),
            );
          } else {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const VerifyEmailView()),
            );
          }
        }
      }
    });
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formkey,
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    const SizedBox(height: 48),

                    //Logo
                    Image.asset(
                      'assets/images/ic_launcher.png',
                      width: 75,
                      height: 75,
                    ).animate().fadeIn(duration: 400.ms).scale(),
                    const SizedBox(height: 32),

                    Text(
                      _isSignUp
                          ? 'Sign up to get started'
                          : 'sign in to your account',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.textGrey,
                      ),
                    ).animate().fadeIn(delay: 300.ms),
                    const SizedBox(height: 36),

                    //Email field
                    CustomTextField(
                      controller: _emailController,
                      label: 'Email',
                      hint: 'Enter your email',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Email is required';
                        }
                        if (!v.contains('@')) {
                          return 'Enter a valid email';
                        }
                        return null;
                      },
                    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
                    const SizedBox(height: 16),

                    //password field
                    CustomTextField(
                      controller: _passwordController,
                      label: 'Password',
                      hint: 'Enter your password',
                      prefixIcon: Icons.lock_outline,
                      obscureText: _obsecurePassword,
                      suffixIcon: IconButton(
                        onPressed: () => setState(() {
                          _obsecurePassword != _obsecurePassword;
                        }),
                        icon: Icon(
                          _obsecurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: AppTheme.textDark,
                          size: 18,
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Password is required';
                        }
                        if (v.trim().length < 6) {
                          return 'Minimu 6 charecters';
                        }
                        return null;
                      },
                    ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1),
                    const SizedBox(height: 32),

                    // ── Forgot password link ──────────────────────────────
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => _showForgotPassword(context, ref),
                        child: const Text(
                          'Forgot Password?',
                          style: TextStyle(
                            color: AppTheme.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1),
                    ),

                    const SizedBox(height: 8),

                    //Email/Password button
                    PrimaryButton(
                      label: _isSignUp ? 'Create Account' : 'Sign In',
                      isLoading: state.isLoading,
                      onPressed: () async {
                        if (_formkey.currentState?.validate() ?? false) {
                          if (_isSignUp) {
                            await vm.signUpWithEmail(
                              _emailController.text,
                              _passwordController.text,
                            );
                          } else {
                            await vm.signInWithEmail(
                              _emailController.text,
                              _passwordController.text,
                            );
                          }
                        }
                      },
                    ).animate().fadeIn(delay: 600.ms),
                    const SizedBox(height: 16),

                    //divider
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsetsGeometry.symmetric(
                            horizontal: 12,
                          ),
                          child: Text(
                            'or',
                            style: TextStyle(color: AppTheme.textGrey),
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ).animate().fadeIn(delay: 700.ms),
                    const SizedBox(height: 16),

                    //Google button
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: OutlinedButton.icon(
                        onPressed: state.isLoading
                            ? null
                            : () => vm.signInWithGoogle(),
                        icon: Image.network(
                          'https://www.google.com/favicon.ico',
                          width: 20,
                          height: 20,
                        ),

                        label: const Text(
                          'Continue with Google',
                          style: TextStyle(
                            color: AppTheme.textDark,
                            fontWeight: .w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppTheme.divider),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadiusGeometry.circular(16),
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: 800.ms),
                    const SizedBox(height: 32),

                    //Toggle sign in/ sign up
                    Row(
                      mainAxisAlignment: .center,
                      children: [
                        Text(
                          _isSignUp
                              ? 'Alredy have an account?'
                              : 'Don\'t have an account',
                          style: const TextStyle(color: AppTheme.textGrey),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _isSignUp = !_isSignUp;
                            });
                            vm.resetState();
                          },
                          child: Text(
                            _isSignUp ? 'Sign In' : 'Sign Up',
                            style: const TextStyle(
                              color: AppTheme.primary,
                              fontWeight: .w700,
                            ),
                          ),
                        ),
                      ],
                    ).animate().fadeIn(delay: 900.ms),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showForgotPassword(BuildContext context, WidgetRef ref) {
    final emailController = TextEditingController();
    final vm = ref.read(authViewModelProvider.notifier);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Forgot Password?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Enter your email and we will send you a reset link.',
              style: TextStyle(fontSize: 13, color: AppTheme.textGrey),
            ),
            const SizedBox(height: 20),

            // email field
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email',
                hintText: 'Enter your email',
                prefixIcon: const Icon(Icons.email_outlined),
                filled: true,
                fillColor: AppTheme.bgStart,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.divider),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppTheme.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // send button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final errorMsg = await vm.sendPasswordResetEmail(
                    emailController.text,
                  );

                  if (context.mounted) {
                    Navigator.pop(context);

                    if (errorMsg != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(errorMsg),
                          backgroundColor: Colors.red,
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Password reset email sent! Check your inbox.',
                          ),
                          backgroundColor: AppTheme.green,
                        ),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Send Reset Link',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
