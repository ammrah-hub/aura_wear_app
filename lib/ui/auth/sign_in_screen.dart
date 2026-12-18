import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/aura_colors.dart';
import '../../core/theme/aura_theme.dart';
import '../../core/utils/aura_validators.dart';
import '../../view_models/aura_app_state.dart';
import 'create_account_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _rememberMe = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final state = context.read<AuraAppState>();
    final ok = await state.signIn(
      _emailController.text.trim(),
      _passwordController.text,
    );
    if (!mounted) return;
    if (!ok && state.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.errorMessage!),
          backgroundColor: AuraColors.error,
        ),
      );
    }
  }

  void _openForgotPassword() {
    final resetEmail = TextEditingController(text: _emailController.text.trim());
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AuraColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          AuraSpacing.lg,
          AuraSpacing.lg,
          AuraSpacing.lg,
          MediaQuery.viewInsetsOf(ctx).bottom + AuraSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Reset Atelier Access', style: AuraTheme.headlineMd()),
            const SizedBox(height: AuraSpacing.xs),
            Text(
              'Enter your registered email address to receive a password reset link.',
              style: AuraTheme.bodyMd(),
            ),
            const SizedBox(height: AuraSpacing.md),
            TextField(
              controller: resetEmail,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'EMAIL ADDRESS',
                prefixIcon: Icon(Icons.mail_outline),
              ),
            ),
            const SizedBox(height: AuraSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final email = resetEmail.text.trim();
                  if (AuraValidators.email(email) != null) {
                    messenger.showSnackBar(
                      const SnackBar(content: Text('Enter a valid email address.')),
                    );
                    return;
                  }
                  await context.read<AuraAppState>().sendPasswordReset(email);
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  messenger.showSnackBar(
                    SnackBar(content: Text('Password reset link sent to $email')),
                  );
                },
                child: const Text('SEND RESET LINK'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = context.select<AuraAppState, bool>((s) => s.isBusy);

    return Scaffold(
      backgroundColor: AuraColors.espressoCharcoal,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Editorial silk & burgundy atmospheric backdrop
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF311216),
                  AuraColors.espressoCharcoal,
                  Color(0xFF3E2427),
                ],
              ),
            ),
          ),
          Positioned(
            top: -90,
            right: -60,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AuraColors.champagneGold.withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned(
            bottom: -110,
            left: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AuraColors.deepBurgundy.withValues(alpha: 0.25),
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
                      // Centered Brand Crest
                      Container(
                        width: 48,
                        height: 48,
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

                      // Frosted Glassmorphic Sign-In Card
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
                                    'ATELIER ACCESS',
                                    style: AuraTheme.labelSm(
                                      color: AuraColors.mutedTaupe,
                                    ).copyWith(letterSpacing: 1.5),
                                  ),
                                  const SizedBox(height: 4),
                                  Text.rich(
                                    TextSpan(
                                      text: 'Welcome ',
                                      style: AuraTheme.headlineLg(),
                                      children: [
                                        TextSpan(
                                          text: 'Back',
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
                                    'Sign in to view your bespoke fittings, orders, and curated bag.',
                                    style: AuraTheme.bodyMd(),
                                  ),
                                  const SizedBox(height: AuraSpacing.lg),

                                  Text(
                                    'EMAIL ADDRESS',
                                    style: AuraTheme.labelSm(
                                      color: AuraColors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  TextFormField(
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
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

                                  Text(
                                    'PASSWORD',
                                    style: AuraTheme.labelSm(
                                      color: AuraColors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  TextFormField(
                                    controller: _passwordController,
                                    obscureText: _obscurePassword,
                                    textInputAction: TextInputAction.done,
                                    onFieldSubmitted: (_) => _submit(),
                                    validator: (v) =>
                                        AuraValidators.password(v, minLength: 6),
                                    decoration: InputDecoration(
                                      hintText: 'Enter your password',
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
                                  const SizedBox(height: AuraSpacing.sm),

                                  Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      MergeSemantics(
                                        child: InkWell(
                                          borderRadius:
                                              BorderRadius.circular(AuraRadii.sm),
                                          onTap: () => setState(
                                            () => _rememberMe = !_rememberMe,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Checkbox(
                                                value: _rememberMe,
                                                activeColor: AuraColors.primary,
                                                onChanged: (v) => setState(
                                                  () => _rememberMe = v ?? true,
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  right: 8,
                                                ),
                                                child: Text(
                                                  'Remember me',
                                                  style: AuraTheme.bodyMd(
                                                    color: AuraColors.onSurface,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: _openForgotPassword,
                                        child: Text(
                                          'Forgot password?',
                                          style: AuraTheme.labelLg(
                                            color: AuraColors.primary,
                                          ).copyWith(fontSize: 12),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AuraSpacing.md),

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
                                                Text('SIGN IN'),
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
                                  const SizedBox(height: AuraSpacing.sm),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'New to AURA WEAR?',
                                        style: AuraTheme.bodyMd(),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute<void>(
                                              builder: (_) =>
                                                  const CreateAccountScreen(),
                                            ),
                                          );
                                        },
                                        child: Text(
                                          'Create Account',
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
}
