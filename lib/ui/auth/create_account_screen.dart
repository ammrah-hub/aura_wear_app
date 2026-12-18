import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/aura_colors.dart';
import '../../core/theme/aura_theme.dart';
import '../../core/utils/aura_validators.dart';
import '../../view_models/aura_app_state.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

   Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final state = context.read<AuraAppState>();
    final ok = await state.signUpCustomer(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (ok) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).popUntil((route) => route.isFirst);
      messenger.clearSnackBars();
      messenger.showSnackBar(
        const SnackBar(content: Text('Welcome to AURA WEAR Atelier')),
      );
    } else if (state.errorMessage != null) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.errorMessage!),
          backgroundColor: AuraColors.error,
        ),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    final isBusy = context.select<AuraAppState, bool>((s) => s.isBusy);

    return Scaffold(
      backgroundColor: AuraColors.espressoCharcoal,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF402C1E),
                  AuraColors.espressoCharcoal,
                  Color(0xFF311216),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AuraSpacing.lg,
                  vertical: AuraSpacing.lg,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AuraColors.warmIvory.withValues(alpha: 0.92),
                          border: Border.all(
                            color: AuraColors.champagneGold.withValues(alpha: 0.6),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'A',
                          style: AuraTheme.headlineMd(color: AuraColors.primary)
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(height: AuraSpacing.sm),
                      Text(
                        'AURA WEAR',
                        style: AuraTheme.headlineMd(color: AuraColors.warmIvory)
                            .copyWith(letterSpacing: 3.5),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Elegance, Designed Your Way.',
                        style: AuraTheme.labelSm(color: AuraColors.champagneBeige)
                            .copyWith(fontStyle: FontStyle.italic),
                      ),
                      const SizedBox(height: AuraSpacing.lg),

                      ClipRRect(
                        borderRadius: BorderRadius.circular(AuraRadii.xl),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AuraColors.warmIvory.withValues(alpha: 0.95),
                              borderRadius: BorderRadius.circular(AuraRadii.xl),
                              border: Border.all(
                                color: AuraColors.champagneGold.withValues(alpha: 0.45),
                              ),
                              boxShadow: AuraShadows.silkFloat,
                            ),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'JOIN THE ATELIER',
                                    style: AuraTheme.labelSm(
                                      color: AuraColors.mutedTaupe,
                                    ).copyWith(letterSpacing: 1.5),
                                  ),
                                  const SizedBox(height: 4),
                                  Text.rich(
                                    TextSpan(
                                      text: 'Create ',
                                      style: AuraTheme.headlineLg(),
                                      children: [
                                        TextSpan(
                                          text: 'Account',
                                          style: AuraTheme.headlineLg(
                                            color: AuraColors.primary,
                                            italic: true,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Save your bespoke measurements and enjoy private couture previews.',
                                    style: AuraTheme.bodyMd(),
                                  ),
                                  const SizedBox(height: AuraSpacing.lg),

                                  _label('FULL NAME'),
                                  TextFormField(
                                    controller: _nameController,
                                    textCapitalization: TextCapitalization.words,
                                    validator: (v) =>
                                        AuraValidators.requiredField(v, 'your full name'),
                                    decoration: const InputDecoration(
                                      hintText: 'Zainab Tariq',
                                      prefixIcon: Icon(
                                        Icons.person_outline,
                                        color: AuraColors.mutedTaupe,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AuraSpacing.md),

                                  _label('EMAIL ADDRESS'),
                                  TextFormField(
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    validator: AuraValidators.email,
                                    decoration: const InputDecoration(
                                      hintText: 'zainab@atelier.pk',
                                      prefixIcon: Icon(
                                        Icons.mail_outline,
                                        color: AuraColors.mutedTaupe,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AuraSpacing.md),

                                  _label('PHONE NUMBER'),
                                  TextFormField(
                                    controller: _phoneController,
                                    keyboardType: TextInputType.phone,
                                    style: AuraTheme.monoMd(size: 14),
                                    validator: AuraValidators.phone,
                                    decoration: const InputDecoration(
                                      hintText: '+92 300 4128910',
                                      prefixIcon: Icon(
                                        Icons.call_outlined,
                                        color: AuraColors.mutedTaupe,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AuraSpacing.md),

                                  _label('PASSWORD'),
                                  TextFormField(
                                    controller: _passwordController,
                                    obscureText: _obscurePassword,
                                    validator: (v) =>
                                        AuraValidators.password(v, minLength: 6),
                                    decoration: InputDecoration(
                                      hintText: 'Create a password',
                                      prefixIcon: const Icon(
                                        Icons.lock_outline,
                                        color: AuraColors.mutedTaupe,
                                      ),
                                      suffixIcon: IconButton(
                                        tooltip: _obscurePassword
                                            ? 'Show password'
                                            : 'Hide password',
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                          color: AuraColors.mutedTaupe,
                                        ),
                                        onPressed: () => setState(
                                          () => _obscurePassword = !_obscurePassword,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AuraSpacing.md),

                                  _label('CONFIRM PASSWORD'),
                                  TextFormField(
                                    controller: _confirmController,
                                    obscureText: _obscureConfirm,
                                    validator: (v) {
                                      if (v != _passwordController.text) {
                                        return 'Passwords do not match.';
                                      }
                                      return null;
                                    },
                                    decoration: InputDecoration(
                                      hintText: 'Confirm your password',
                                      prefixIcon: const Icon(
                                        Icons.verified_user_outlined,
                                        color: AuraColors.mutedTaupe,
                                      ),
                                      suffixIcon: IconButton(
                                        tooltip: _obscureConfirm
                                            ? 'Show password'
                                            : 'Hide password',
                                        icon: Icon(
                                          _obscureConfirm
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                          color: AuraColors.mutedTaupe,
                                        ),
                                        onPressed: () => setState(
                                          () => _obscureConfirm = !_obscureConfirm,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AuraSpacing.lg),

                                  SizedBox(
                                    width: double.infinity,
                                    child: FilledButton(
                                      onPressed: isBusy ? null : _submit,
                                      child: isBusy
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: AuraColors.warmIvory,
                                              ),
                                            )
                                          : const Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text('CREATE ACCOUNT'),
                                                SizedBox(width: 8),
                                                Icon(Icons.arrow_forward, size: 18),
                                              ],
                                            ),
                                    ),
                                  ),
                                  const SizedBox(height: AuraSpacing.md),
                                  Divider(
                                    color: AuraColors.champagneGold
                                        .withValues(alpha: 0.35),
                                  ),
                                  const SizedBox(height: AuraSpacing.xs),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Already have an account?',
                                        style: AuraTheme.bodyMd(),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: Text(
                                          'Sign In',
                                          style: AuraTheme.labelLg(
                                            color: AuraColors.primary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: AuraTheme.labelSm(color: AuraColors.onSurfaceVariant),
        ),
      );
}
