import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/brandy_theme.dart';
import '../../../providers/auth_provider.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  void _register() {
    ref.read(authProvider.notifier).register(
      _emailController.text,
      _passwordController.text,
      _fullNameController.text,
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
              // ── Back button ──
              IconButton(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back_ios_new, color: BrandyColors.textSecondary, size: 20),
                style: IconButton.styleFrom(
                  backgroundColor: BrandyColors.offWhite,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 24),

              // ── Header ──
              Text('Create Account', style: BrandyTypography.displayLarge),
              const SizedBox(height: 8),
              Text(
                'Join BrandPulse and start crafting your creator identity.',
                style: BrandyTypography.bodyMedium,
              ),
              const SizedBox(height: 40),

              // ── Full name ──
              Text('Full Name', style: BrandyTypography.titleSmall),
              const SizedBox(height: 8),
              TextField(
                controller: _fullNameController,
                style: BrandyTypography.bodyLarge,
                decoration: const InputDecoration(
                  hintText: 'Jane Doe',
                  prefixIcon: Icon(Icons.person_outline, color: BrandyColors.textMuted),
                ),
              ),
              const SizedBox(height: 20),

              // ── Email ──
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

              // ── Password ──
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

              // ── Register button ──
              SizedBox(
                width: double.infinity,
                child: authState.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: _register,
                        child: const Text('Create Account'),
                      ),
              ),
              const SizedBox(height: 16),

              // ── Sign in link ──
              Center(
                child: TextButton(
                  onPressed: () => context.pop(),
                  child: RichText(
                    text: TextSpan(
                      style: BrandyTypography.bodyMedium,
                      children: [
                        const TextSpan(text: 'Already have an account? '),
                        TextSpan(
                          text: 'Sign In',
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
