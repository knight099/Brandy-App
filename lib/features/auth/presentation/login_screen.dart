import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/brandy_theme.dart';
import '../../../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  void _login() {
    ref.read(authProvider.notifier).login(
      _emailController.text,
      _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),

              // ── Logo area ──
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: BrandyColors.mintGreen.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: BrandyColors.mintGreenDark.withOpacity(0.3)),
                  ),
                  child: const Icon(Icons.auto_awesome, size: 32, color: BrandyColors.mintGreenDark),
                ),
              ),
              const SizedBox(height: 32),

              // ── Welcome text ──
              Center(
                child: Text('BrandPulse', style: BrandyTypography.displayLarge),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Sign in to your creative workspace',
                  style: BrandyTypography.bodyMedium,
                ),
              ),
              const SizedBox(height: 48),

              // ── Email field ──
              Text('Email', style: BrandyTypography.titleSmall),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: BrandyTypography.bodyLarge,
                decoration: const InputDecoration(
                  hintText: 'you@example.com',
                  prefixIcon: Icon(Icons.mail_outline, color: BrandyColors.textMuted),
                ),
              ),
              const SizedBox(height: 20),

              // ── Password field ──
              Text('Password', style: BrandyTypography.titleSmall),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                style: BrandyTypography.bodyLarge,
                decoration: InputDecoration(
                  hintText: '••••••••',
                  prefixIcon: const Icon(Icons.lock_outline, color: BrandyColors.textMuted),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: BrandyColors.textMuted,
                    ),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ── Error ──
              if (authState.error != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: BrandyColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: BrandyColors.error.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: BrandyColors.error, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(authState.error!, style: BrandyTypography.bodySmall.copyWith(color: BrandyColors.error)),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 32),

              // ── Login button ──
              SizedBox(
                width: double.infinity,
                child: authState.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: _login,
                        child: const Text('Sign In'),
                      ),
              ),
              const SizedBox(height: 20),

              // ── Register link ──
              Center(
                child: TextButton(
                  onPressed: () => context.push('/register'),
                  child: RichText(
                    text: TextSpan(
                      style: BrandyTypography.bodyMedium,
                      children: [
                        const TextSpan(text: "Don't have an account? "),
                        TextSpan(
                          text: 'Register',
                          style: BrandyTypography.bodyMedium.copyWith(
                            color: BrandyColors.mintGreenDark,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
