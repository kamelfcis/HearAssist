import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../../shared/widgets/app_logo.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/premium_audio_background.dart';
import '../providers/auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _phoneNumber;
  bool _isSignUp = false;
  late final AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat();
  }

  @override
  void dispose() {
    _bgController.dispose();
    _fullNameController.dispose();
    _emailController.dispose();
    _confirmPasswordController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    ref.listen(authControllerProvider, (_, next) {
      if (next.hasError) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next.error.toString())));
      }
    });

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: PremiumAudioBackground(animation: _bgController),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final viewInsets = MediaQuery.of(context).viewInsets;
                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    24,
                    24,
                    24 + viewInsets.bottom,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 48,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: GlassCard(
                          padding: const EdgeInsets.all(22),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const AppLogo(
                                  size: 104,
                                  showFrame: false,
                                  paddingFactor: 0.0,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  _isSignUp
                                      ? 'Create your account'
                                      : 'Welcome to Hear Assist',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineMedium,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _isSignUp
                                      ? 'Start capturing lectures and smart notes.'
                                      : 'Sign in to manage your recorded lectures securely.',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 24),
                                if (_isSignUp) ...[
                                  TextFormField(
                                    controller: _fullNameController,
                                    decoration: const InputDecoration(
                                      labelText: 'Full Name',
                                    ),
                                    validator: (v) {
                                      if (!_isSignUp) return null;
                                      if (v == null || v.trim().length < 2) {
                                        return 'Enter your full name';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 12),
                                  IntlPhoneField(
                                    decoration: const InputDecoration(
                                      labelText: 'Phone Number',
                                    ),
                            initialCountryCode: 'EG',
                                    disableLengthCheck: false,
                                    onChanged: (phone) =>
                                        _phoneNumber = phone.completeNumber,
                                    validator: (phone) {
                                      if (!_isSignUp) return null;
                                      if (phone == null ||
                                          phone.number.trim().isEmpty) {
                                        return 'Enter your phone number';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                TextFormField(
                                  controller: _emailController,
                                  decoration: const InputDecoration(
                                    labelText: 'Email',
                                  ),
                                  validator: (v) =>
                                      (v == null || !v.contains('@'))
                                      ? 'Enter a valid email'
                                      : null,
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Password',
                                  ),
                                  validator: (v) => (v == null || v.length < 6)
                                      ? 'Min 6 chars'
                                      : null,
                                ),
                                if (_isSignUp) ...[
                                  const SizedBox(height: 12),
                                  TextFormField(
                                    controller: _confirmPasswordController,
                                    obscureText: true,
                                    decoration: const InputDecoration(
                                      labelText: 'Repeat Password',
                                    ),
                                    validator: (v) {
                                      if (!_isSignUp) return null;
                                      if (v == null || v.isEmpty) {
                                        return 'Repeat your password';
                                      }
                                      if (v != _passwordController.text) {
                                        return 'Passwords do not match';
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                                const SizedBox(height: 18),
                                if (!_isSignUp)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        onPressed: authState.isLoading
                                            ? null
                                            : () => context.push(
                                                  AppRoutes.forgotPassword,
                                                ),
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                        ),
                                        child: Text(
                                          'Forgot password?',
                                          style: TextStyle(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                FilledButton(
                                  onPressed: authState.isLoading
                                      ? null
                                      : () async {
                                          if (!_formKey.currentState!
                                              .validate()) {
                                            return;
                                          }
                                          final controller = ref.read(
                                            authControllerProvider.notifier,
                                          );
                                          if (_isSignUp) {
                                            await controller.signUp(
                                              fullName: _fullNameController.text
                                                  .trim(),
                                              phoneNumber: _phoneNumber ?? '',
                                              email: _emailController.text
                                                  .trim(),
                                              password: _passwordController.text
                                                  .trim(),
                                            );
                                            if (!context.mounted) return;
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Confirmation email sent. Please verify your email before signing in.',
                                                ),
                                              ),
                                            );
                                            setState(() => _isSignUp = false);
                                            _confirmPasswordController.clear();
                                          } else {
                                            await controller.signIn(
                                              email: _emailController.text
                                                  .trim(),
                                              password: _passwordController.text
                                                  .trim(),
                                            );
                                          }
                                        },
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size.fromHeight(52),
                                  ),
                                  child: Text(
                                    _isSignUp ? 'Create Account' : 'Sign In',
                                  ),
                                ),
                                TextButton(
                                  onPressed: authState.isLoading
                                      ? null
                                      : () => setState(
                                          () => _isSignUp = !_isSignUp,
                                        ),
                                  child: Text(
                                    _isSignUp
                                        ? 'Already have an account? Sign in'
                                        : 'New here? Create account',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
