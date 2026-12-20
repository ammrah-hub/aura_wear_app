import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/aura_colors.dart';
import '../../core/theme/aura_theme.dart';
import '../../core/utils/aura_validators.dart';
import '../../view_models/aura_app_state.dart';
import 'create_account_screen.dart';

// ---------------------------------------------------------------------------
// MODEL PHOTOS
// To use your own photo: save it as assets/images/signin_model.jpg and list
// `assets/images/` under `flutter: assets:` in pubspec.yaml. It is tried
// first; if missing, the online model photos below are used automatically.
// ---------------------------------------------------------------------------
String _px(int id) =>
    'https://images.pexels.com/photos/$id/pexels-photo-$id.jpeg?auto=compress&cs=tinysrgb&w=1200';

final List<String> _kSignInPhotos = [
  _px(35661027),
  _px(35905271),
  _px(35661024),
  _px(41398110),
];

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  // ---- Palette (UI only) ----
  static const Color _cream = Color(0xFFF4F1EC);
  static const Color _ink = Color(0xFF111010);
  static const Color _blush = Color(0xFFF3B9A6);
  static const Color _crimson = Color(0xFFB11226);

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

  // ---------- small style helpers ----------
  TextStyle _thin(
    double size, {
    Color? color,
    bool italic = false,
    FontWeight w = FontWeight.w300,
    double h = 1.05,
    double ls = 0,
  }) =>
      AuraTheme.displayLg(color: color ?? _ink, italic: italic).copyWith(
        fontSize: size,
        fontWeight: w,
        height: h,
        letterSpacing: ls,
      );

  TextStyle _mono(double size, {Color? color, FontWeight w = FontWeight.w600}) =>
      AuraTheme.monoMd(color: color ?? _ink, size: size, weight: w);

  // Minimal underline field with an ink focus line.
  InputDecoration _fieldDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    UnderlineInputBorder line(Color c, double w) => UnderlineInputBorder(
          borderSide: BorderSide(color: c, width: w),
        );
    return InputDecoration(
      hintText: hint,
      hintStyle: AuraTheme.bodyMd(color: _ink.withValues(alpha: 0.38)),
      prefixIcon: Icon(icon, color: _ink.withValues(alpha: 0.75), size: 20),
      suffixIcon: suffix,
      filled: false,
      contentPadding: const EdgeInsets.symmetric(vertical: 16),
      border: line(_ink.withValues(alpha: 0.3), 1),
      enabledBorder: line(_ink.withValues(alpha: 0.3), 1),
      focusedBorder: line(_ink, 1.8),
      errorBorder: line(_crimson, 1.2),
      focusedErrorBorder: line(_crimson, 1.8),
    );
  }

  Widget _fieldLabel(String text) => Text(
        text,
        style: _mono(10, color: _ink.withValues(alpha: 0.65)),
      );

  @override
  Widget build(BuildContext context) {
    final isBusy = context.select<AuraAppState, bool>((s) => s.isBusy);

    return Scaffold(
      backgroundColor: _cream,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                // ---------- MODEL HERO ----------
                SizedBox(
                  height: 400,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _SlowZoom(child: _ChainImage(sources: _kSignInPhotos)),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.25),
                                  _cream.withValues(alpha: 0.0),
                                  _cream.withValues(alpha: 0.92),
                                  _cream,
                                ],
                                stops: const [0.0, 0.3, 0.8, 1.0],
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Logo
                      Positioned(
                        left: 24,
                        top: 0,
                        child: SafeArea(
                          bottom: false,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 30,
                                  height: 30,
                                  alignment: Alignment.center,
                                  decoration: const BoxDecoration(
                                    color: _crimson,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    'A',
                                    style: _thin(
                                      17,
                                      color: Colors.white,
                                      w: FontWeight.w500,
                                      h: 1.0,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Aura Wear',
                                  style: _thin(
                                    24,
                                    color: Colors.white,
                                    w: FontWeight.w400,
                                    h: 1.0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Heading
                      Positioned(
                        left: 24,
                        right: 24,
                        bottom: 14,
                        child: _FadeSlide(
                          delay: const Duration(milliseconds: 150),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 9,
                                    height: 9,
                                    decoration: const BoxDecoration(
                                      color: _crimson,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text('ATELIER ACCESS', style: _mono(10)),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text.rich(
                                TextSpan(
                                  text: 'Welcome\n',
                                  style: _thin(52, ls: 0.5, h: 1.0),
                                  children: [
                                    TextSpan(
                                      text: 'Back.',
                                      style: _thin(
                                        52,
                                        color: _crimson,
                                        italic: true,
                                        w: FontWeight.w400,
                                        h: 1.0,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ---------- TILTED RIBBONS ----------
                SizedBox(
                  height: 84,
                  child: ClipRect(
                    child: Stack(
                      children: [
                        Positioned(
                          left: -24,
                          right: -24,
                          top: 14,
                          child: Transform.rotate(
                            angle: 0.03,
                            child: _Ribbon(
                              color: _blush,
                              textColor: _ink,
                              reverse: true,
                              text: 'Sign In  ✦  Sign In  ✦  Sign In  ✦  ',
                            ),
                          ),
                        ),
                        Positioned(
                          left: -24,
                          right: -24,
                          top: 28,
                          child: Transform.rotate(
                            angle: -0.03,
                            child: _Ribbon(
                              color: _ink,
                              textColor: Colors.white,
                              reverse: false,
                              text:
                                  'Aura Couture  ✦  Bespoke  ✦  New Season  ✦  ',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ---------- FORM ----------
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
                  child: _FadeSlide(
                    delay: const Duration(milliseconds: 350),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sign in to view your bespoke fittings, orders, and curated bag.',
                            style: AuraTheme.bodyMd(
                              color: _ink.withValues(alpha: 0.72),
                            ),
                          ),
                          const SizedBox(height: 26),

                          _fieldLabel('EMAIL ADDRESS'),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            validator: AuraValidators.email,
                            cursorColor: _crimson,
                            decoration: _fieldDecoration(
                              hint: 'zainab@atelier.pk',
                              icon: Icons.mail_outline,
                            ),
                          ),
                          const SizedBox(height: 18),

                          _fieldLabel('PASSWORD'),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _submit(),
                            validator: (v) =>
                                AuraValidators.password(v, minLength: 6),
                            cursorColor: _crimson,
                            decoration: _fieldDecoration(
                              hint: 'Enter your password',
                              icon: Icons.lock_outline,
                              suffix: IconButton(
                                tooltip: _obscurePassword
                                    ? 'Show password'
                                    : 'Hide password',
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: _ink.withValues(alpha: 0.55),
                                  size: 20,
                                ),
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              MergeSemantics(
                                child: InkWell(
                                  onTap: () => setState(
                                    () => _rememberMe = !_rememberMe,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Checkbox(
                                        value: _rememberMe,
                                        activeColor: _ink,
                                        checkColor: Colors.white,
                                        side: const BorderSide(
                                          color: _ink,
                                          width: 1.2,
                                        ),
                                        shape: const RoundedRectangleBorder(),
                                        onChanged: (v) => setState(
                                          () => _rememberMe = v ?? true,
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.only(right: 8),
                                        child: Text(
                                          'Remember me',
                                          style: AuraTheme.bodyMd(color: _ink),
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
                                  style: AuraTheme.labelLg(color: _crimson)
                                      .copyWith(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          SizedBox(
                            width: double.infinity,
                            height: 58,
                            child: FilledButton(
                              onPressed: isBusy ? null : _submit,
                              style: FilledButton.styleFrom(
                                backgroundColor: _ink,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor:
                                    _ink.withValues(alpha: 0.55),
                                disabledForegroundColor: Colors.white,
                                shape: const RoundedRectangleBorder(),
                                textStyle: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 2.2,
                                  fontSize: 14,
                                ),
                              ),
                              child: isBusy
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text('SIGN IN'),
                                        SizedBox(width: 10),
                                        Icon(Icons.arrow_forward, size: 18),
                                      ],
                                    ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          Divider(
                            height: 1,
                            color: _ink.withValues(alpha: 0.25),
                          ),
                          const SizedBox(height: 8),
                          Center(
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  'New to AURA WEAR?',
                                  style: AuraTheme.bodyMd(color: _ink),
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
                                    style: AuraTheme.labelLg(color: _crimson),
                                  ),
                                ),
                              ],
                            ),
                          ),
                                                const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              context.read<AuraAppState>().continueAsGuest(),
                          icon: const Icon(Icons.explore_outlined, size: 18),
                          label: const Text('BROWSE & ORDER AS GUEST'),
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
      ),
    );
  }
}

// ===========================================================================
// Reusable UI pieces
// ===========================================================================

/// Tries each source in order (asset or network) until one loads.
class _ChainImage extends StatelessWidget {
  const _ChainImage({
    required this.sources,
    this.index = 0,
    this.alignment = Alignment.topCenter,
  });

  final List<String> sources;
  final int index;
  final Alignment alignment;

  Widget _placeholder({bool icon = false}) => ColoredBox(
        color: const Color(0xFFE6DCD2),
        child: icon
            ? const Center(
                child: Icon(
                  Icons.checkroom,
                  size: 48,
                  color: Color(0xFFB11226),
                ),
              )
            : null,
      );

  @override
  Widget build(BuildContext context) {
    if (index >= sources.length) return _placeholder(icon: true);
    final src = sources[index];
    Widget next() => _ChainImage(
          sources: sources,
          index: index + 1,
          alignment: alignment,
        );
    if (src.startsWith('http')) {
      return Image.network(
        src,
        fit: BoxFit.cover,
        alignment: alignment,
        width: double.infinity,
        height: double.infinity,
        gaplessPlayback: true,
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : _placeholder(),
        errorBuilder: (_, __, ___) => next(),
      );
    }
    return Image.asset(
      src,
      fit: BoxFit.cover,
      alignment: alignment,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, __, ___) => next(),
    );
  }
}

/// Slow, gentle zoom that loops (Ken Burns).
class _SlowZoom extends StatefulWidget {
  const _SlowZoom({required this.child});

  final Widget child;

  @override
  State<_SlowZoom> createState() => _SlowZoomState();
}

class _SlowZoomState extends State<_SlowZoom>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (context, child) =>
            Transform.scale(scale: 1.04 + 0.06 * _c.value, child: child),
      ),
    );
  }
}

/// Fade + slide-up entrance with an optional delay.
class _FadeSlide extends StatelessWidget {
  const _FadeSlide({required this.child, this.delay = Duration.zero});

  final Widget child;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: Future<void>.delayed(delay),
      builder: (context, snap) {
        final ready = snap.connectionState == ConnectionState.done;
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: ready ? 1 : 0),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeOutCubic,
          builder: (context, v, child) => Opacity(
            opacity: v,
            child: Transform.translate(
              offset: Offset(0, 40 * (1 - v)),
              child: child,
            ),
          ),
          child: child,
        );
      },
    );
  }
}

/// Endlessly scrolling text; [reverse] flips the direction.
class _Marquee extends StatefulWidget {
  const _Marquee({
    required this.text,
    required this.style,
    this.reverse = false,
  });

  final String text;
  final TextStyle style;
  final bool reverse;

  @override
  State<_Marquee> createState() => _MarqueeState();
}

class _MarqueeState extends State<_Marquee>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 22),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tp = TextPainter(
      text: TextSpan(text: widget.text, style: widget.style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final w = tp.width;

    Widget segment() => Text(
          widget.text,
          style: widget.style,
          maxLines: 1,
          softWrap: false,
        );

    return ClipRect(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final dx = widget.reverse ? -w * (1 - _c.value) : -w * _c.value;
          return OverflowBox(
            alignment: Alignment.centerLeft,
            minWidth: 0,
            maxWidth: double.infinity,
            child: Transform.translate(
              offset: Offset(dx, 0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [segment(), segment(), segment(), segment()],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Ribbon extends StatelessWidget {
  const _Ribbon({
    required this.color,
    required this.textColor,
    required this.text,
    required this.reverse,
  });

  final Color color;
  final Color textColor;
  final String text;
  final bool reverse;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      color: color,
      child: _Marquee(
        text: text,
        reverse: reverse,
        style: AuraTheme.displayLg(color: textColor, italic: true).copyWith(
          fontSize: 19,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}