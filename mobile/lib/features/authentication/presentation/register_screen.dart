import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/ss_buttons.dart';
import '../../../core/widgets/ss_cards.dart';
import '../../../core/widgets/ss_inputs.dart';
import 'auth_controller.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(authControllerProvider.notifier).register(
          fullName: _nameCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text,
        );
    if (!mounted) return;
    if (ok) {
      context.go('/home');
    } else {
      final err = ref.read(authControllerProvider).errorMessage;
      if (err != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SsBackHeader(title: 'Create account'),
                const SizedBox(height: 14),
                Text(
                  'Your next chapter\nstarts here.',
                  style: AppTypography.editorialDisplay(size: 31),
                ),
                const SizedBox(height: 8),
                Text(
                  'Create an account to book repairs and discover rental styles.',
                  style: AppTypography.caption(size: 12.5),
                ),
                const SizedBox(height: 18),
                SsTextField(
                  label: 'Full name',
                  controller: _nameCtrl,
                  hintText: 'Your name',
                  validator: (v) =>
                      v == null || v.trim().length < 2 ? 'Enter your full name' : null,
                ),
                const SizedBox(height: 14),
                SsTextField(
                  label: 'Email address',
                  controller: _emailCtrl,
                  hintText: 'name@example.com',
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) =>
                      v == null || !v.contains('@') ? 'Enter a valid email address' : null,
                ),
                const SizedBox(height: 14),
                SsTextField(
                  label: 'Password',
                  controller: _passwordCtrl,
                  hintText: 'Create a password (min. 8 characters)',
                  obscureText: _obscure,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      size: 18,
                      color: AppColors.secondaryText,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                  validator: (v) =>
                      v == null || v.length < 8 ? 'Minimum 8 characters required' : null,
                ),
                const SizedBox(height: 14),
                SsTextField(
                  label: 'Confirm password',
                  controller: _confirmCtrl,
                  hintText: 'Re-enter password',
                  obscureText: _obscure,
                  validator: (v) =>
                      v != _passwordCtrl.text ? 'Passwords do not match' : null,
                ),
                const SizedBox(height: 14),
                Text(
                  'By continuing, you agree to our Terms & Privacy Policy.',
                  style: AppTypography.caption(size: 10.5),
                ),
                const SizedBox(height: 18),
                SsPrimaryButton(
                  label: 'Create account',
                  isLoading: auth.isBusy,
                  onPressed: _submit,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Already have an account? ', style: AppTypography.caption(size: 12)),
                    GestureDetector(
                      onTap: () => context.go('/login'),
                      child: Text(
                        'Sign in',
                        style: AppTypography.caption(size: 12, color: AppColors.primaryText)
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
