import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/google_sign_in_button.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import 'forgot_password_screen.dart';
import 'otp_screen.dart';
import 'signup_screen.dart';

/// Shown after Splash — login is the app's front door, but
/// guest checkout is still a real, supported path (the backend allows it),
/// so it stays reachable via "Continue as Guest" rather than being removed.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with WidgetsBindingObserver {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // If the app was paused (e.g. while Google Sign-in web tab was open)
      // and has now resumed, wait briefly for any deep link callback.
      // If the bloc is still in loading after 1200ms, refresh session state
      // so the user is never permanently stuck with disabled buttons.
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (!mounted) return;
        final authState = context.read<AuthBloc>().state;
        if (authState is AuthLoading) {
          context.read<AuthBloc>().add(const AuthEvent.sessionChecked());
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Log In')),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state case AuthError(:final message)) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
          }
        },
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                ).animate().fadeIn(duration: 350.ms).slideY(
                      begin: 0.2,
                      duration: 350.ms,
                      curve: Curves.easeOutCubic,
                    ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password'),
                ).animate(delay: 80.ms).fadeIn(duration: 350.ms).slideY(
                      begin: 0.2,
                      duration: 350.ms,
                      curve: Curves.easeOutCubic,
                    ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
                    ),
                    child: const Text('Forgot password?'),
                  ),
                ).animate(delay: 150.ms).fadeIn(duration: 350.ms),
                const SizedBox(height: 12),
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) => AppButton(
                    label: 'Log In',
                    isLoading: state is AuthLoading,
                    onPressed: () {
                      final email = _emailController.text.trim();
                      final password = _passwordController.text;
                      if (email.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please enter your email.')),
                        );
                        return;
                      }
                      if (password.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please enter your password.')),
                        );
                        return;
                      }
                      context.read<AuthBloc>().add(
                            AuthEvent.loggedInWithPassword(email, password),
                          );
                    },
                  ),
                ).animate(delay: 220.ms).fadeIn(duration: 350.ms).slideY(
                      begin: 0.2,
                      duration: 350.ms,
                      curve: Curves.easeOutCubic,
                    ),
                const SizedBox(height: 12),
                AppButton(
                  label: 'Log In With a Code Instead',
                  isOutlined: true,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const OtpScreen()),
                  ),
                ).animate(delay: 280.ms).fadeIn(duration: 350.ms).slideY(
                      begin: 0.2,
                      duration: 350.ms,
                      curve: Curves.easeOutCubic,
                    ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Expanded(child: Divider(color: Color(0xFFE2E8F0))),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        'OR',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade500,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    const Expanded(child: Divider(color: Color(0xFFE2E8F0))),
                  ],
                ).animate(delay: 310.ms).fadeIn(duration: 300.ms),
                const SizedBox(height: 20),
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) => GoogleSignInButton(
                    isLoading: state is AuthLoading,
                    onPressed: () => context.read<AuthBloc>().add(const AuthEvent.googleSignInRequested()),
                  ),
                ).animate(delay: 340.ms).fadeIn(duration: 350.ms).slideY(
                      begin: 0.2,
                      duration: 350.ms,
                      curve: Curves.easeOutCubic,
                    ),
                const SizedBox(height: 24),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SignupScreen()),
                  ),
                  child: const Text(
                    "Don't have an account? Sign up",
                    style: TextStyle(color: AppColors.brandPrimary, fontWeight: FontWeight.w600),
                  ),
                ).animate(delay: 400.ms).fadeIn(duration: 350.ms),
                TextButton(
                  onPressed: () => context.go('/onboarding'),
                  child: const Text(
                    'Continue as Guest',
                    style: TextStyle(color: AppColors.textSecondaryLight, fontWeight: FontWeight.w600),
                  ),
                ).animate(delay: 450.ms).fadeIn(duration: 350.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
