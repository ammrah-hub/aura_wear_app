import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/aura_colors.dart';
import '../../../core/theme/aura_theme.dart';
import '../../../core/utils/aura_formatters.dart';
import '../../../core/widgets/aura_chrome.dart';
import '../../../data/models/product.dart';
import '../../../view_models/aura_app_state.dart';
import 'product_details_screen.dart';

// ---------------------------------------------------------------------------
// MODEL PHOTOS
// To use your own hero photo: save it as assets/images/hero_model.jpg and list
// `assets/images/` under `flutter: assets:` in pubspec.yaml. It is tried first;
// if it is missing the online model photos below are used automatically.
// ---------------------------------------------------------------------------
String _px(int id) =>
    'https://images.pexels.com/photos/$id/pexels-photo-$id.jpeg?auto=compress&cs=tinysrgb&w=1200';

const List<int> _kPoolIds = [
  31874451,
  25184999,
  20792015,
  26970930,
  25288453,
  20690508,
  31874448,
  25730395,
  20777203,
  35324626,
  25184952,
  20690516,
  28213789,
  35344027,
  20382082,
];

/// A list of model photos starting at [i]; later ones act as fallbacks.
List<String> _look(int i) => [
      for (var k = 0; k < _kPoolIds.length; k++)
        _px(_kPoolIds[(i + k) % _kPoolIds.length]),
    ];

final List<String> _kHeroPhotos = [
  'assets/images/hero_model.jpg',
  _px(35661024),
  _px(35661027),
  ..._look(0),
];

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({
    super.key,
    required this.onExploreShop,
    required this.onOpenStitching,
    required this.onOpenBag,
    required this.onOpenDrawer,
  });

  final VoidCallback onExploreShop;
  final VoidCallback onOpenStitching;
  final VoidCallback onOpenBag;
  final VoidCallback onOpenDrawer;

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen>
    with TickerProviderStateMixin {
  // ---- Palette (UI only) ----
  static const Color _cream = Color(0xFFF4F1EC);
  static const Color _ink = Color(0xFF111010);
  static const Color _blush = Color(0xFFF3B9A6);
  static const Color _crimson = Color(0xFFB11226);
  static const Color _panel = Color(0xFFEDEAE6);

  int _selectedEditIndex = 0;

  late final AnimationController _introCtrl;
  late final AnimationController _driftCtrl;
  late final AnimationController _spinCtrl;
  final ScrollController _scrollCtrl = ScrollController();

  late final Animation<double> _tL1 = _iv(0.10, 0.55);
  late final Animation<double> _tL2 = _iv(0.22, 0.67);
  late final Animation<double> _tL3 = _iv(0.34, 0.80);
  late final Animation<double> _tCta = _iv(0.55, 1.00);

  static const _editorialStories = [
    (
      num: '(01)',
      chip: 'Noor Bridal',
      headline: 'there she\nshines.',
      tag: 'ISSUE NO. 01 • HAND-KNOTTED ZARDOZI',
      desc:
          'Heirloom pearl tilla, antique dabka, and sheer ivory organza crafted for royal celebrations.',
      accent: Color(0xFFB11226),
    ),
    (
      num: '(02)',
      chip: 'Zari Silk',
      headline: 'molten\nsilk.',
      tag: 'ISSUE NO. 02 • PURE HANDLOOM',
      desc:
          'Luminous raw silk ensembles tailored with deep crimson and antique champagne threadwork.',
      accent: Color(0xFF8C621E),
    ),
    (
      num: '(03)',
      chip: 'Bespoke',
      headline: 'cut to\nmeasure.',
      tag: 'ISSUE NO. 03 • ATELIER TAILORING',
      desc:
          'Order any ensemble unstitched or add custom hand-tailoring to your exact silhouette.',
      accent: Color(0xFF1F1B1A),
    ),
  ];

  Animation<double> _iv(double a, double b) => CurvedAnimation(
        parent: _introCtrl,
        curve: Interval(a, b, curve: Curves.easeOutCubic),
      );

  @override
  void initState() {
    super.initState();
    _introCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..forward();
    _driftCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);
    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    )..repeat();
  }

  @override
  void dispose() {
    _introCtrl.dispose();
    _driftCtrl.dispose();
    _spinCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _openProduct(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailsScreen(productId: product.id),
      ),
    );
  }

  void _quickAdd(Product product) {
    context.read<AuraAppState>().addToBag(product);
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${product.name} added to your bag')),
    );
  }

  // ---------- small style helpers ----------
  TextStyle _thin(
    double size, {
    Color? color,
    bool italic = false,
    double ls = 0,
    FontWeight w = FontWeight.w300,
    double h = 1.05,
  }) =>
      AuraTheme.displayLg(color: color ?? _ink, italic: italic).copyWith(
        fontSize: size,
        fontWeight: w,
        letterSpacing: ls,
        height: h,
      );

  TextStyle _mono(
    double size, {
    Color? color,
    FontWeight w = FontWeight.w600,
  }) =>
      AuraTheme.monoMd(color: color ?? _ink, size: size, weight: w);

  Widget _intro(
    Animation<double> t,
    Widget child, {
    Offset from = const Offset(0, 30),
  }) {
    return AnimatedBuilder(
      animation: t,
      child: child,
      builder: (context, child) => Opacity(
        opacity: t.value,
        child: Transform.translate(
          offset: Offset(from.dx * (1 - t.value), from.dy * (1 - t.value)),
          child: child,
        ),
      ),
    );
  }

  Widget _solidBtn(String label, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          color: _ink,
          child: Text(label, style: _mono(11, color: Colors.white)),
        ),
      );

  Widget _outlineBtn(String label, VoidCallback onTap, {Color? color}) {
    final c = color ?? _ink;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
        decoration: BoxDecoration(border: Border.all(color: c, width: 1)),
        child: Text(label, style: _mono(11, color: c)),
      ),
    );
  }

  // Hero title: built exactly once, three lines (staggered fade-in).
  Widget _heroTitle(double fs, double lineW) {
    const words = ['ELEGANCE', 'DESIGNED', 'YOUR WAY'];
    final indents = [lineW * 0.02, lineW * 0.14, lineW * 0.26];
    final anims = [_tL1, _tL2, _tL3];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(words.length, (i) {
        final line = FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: indents[i]),
              Text(
                words[i],
                maxLines: 1,
                softWrap: false,
                style: _thin(fs, ls: 1.5, h: 1.0),
              ),
            ],
          ),
        );
        return SizedBox(
          width: double.infinity,
          child: _intro(
            anims[i],
            i == 0
                ? Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: indents[0] - fs * 0.12,
                        top: fs * 0.02,
                        child: Container(
                          width: fs * 0.95,
                          height: fs * 0.95,
                          decoration: const BoxDecoration(
                            color: _crimson,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      line,
                    ],
                  )
                : line,
            from: const Offset(0, 44),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuraAppState>();
    final products = state.customerProducts;
    final bagCount = state.bagItemCount;
    final story = _editorialStories[_selectedEditIndex];
    final size = MediaQuery.sizeOf(context);
    final heroH = math.min(size.height * 0.92, 760.0);
    final fs = math.min(size.width, 520.0) * 0.125;
    final lineW = size.width - 40;

    final heroSources = <String>[
      ..._kHeroPhotos,
      for (final p in products.take(2))
        if (p.imageUrls.isNotEmpty) p.imageUrls.first,
    ];

    final arrivalCount = products.isEmpty ? 4 : math.min(products.length, 8);

    return Scaffold(
      backgroundColor: _cream,
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scrollCtrl,
            physics: const BouncingScrollPhysics(),
            slivers: [
              // 1. HERO — model photo with staggered editorial title + buttons below
              SliverToBoxAdapter(
                child: SizedBox(
                  height: heroH,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRect(
                        child: AnimatedBuilder(
                          animation: Listenable.merge(
                            [_scrollCtrl, _driftCtrl, _introCtrl],
                          ),
                          builder: (context, child) {
                            final off = _scrollCtrl.hasClients
                                ? math.max(0.0, _scrollCtrl.offset)
                                : 0.0;
                            final zoom = 1.04 +
                                0.05 * _driftCtrl.value +
                                0.10 *
                                    (1 -
                                        Curves.easeOutCubic
                                            .transform(_introCtrl.value));
                            return Transform.translate(
                              offset: Offset(0, off * 0.3),
                              child: Transform.scale(
                                scale: zoom,
                                child: child,
                              ),
                            );
                          },
                          child: _ChainImage(sources: heroSources),
                        ),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.22),
                                  _cream.withValues(alpha: 0.0),
                                  _cream.withValues(alpha: 0.9),
                                  _cream,
                                ],
                                stops: const [0.0, 0.3, 0.78, 1.0],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 20,
                        right: 20,
                        bottom: 28,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _heroTitle(fs, lineW),
                            const SizedBox(height: 18),
                            _intro(
                              _tCta,
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  _solidBtn(
                                    'SHOP COLLECTION →',
                                    widget.onExploreShop,
                                  ),
                                  _outlineBtn(
                                    'BESPOKE STUDIO ↗',
                                    widget.onOpenStitching,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),


              // 2. TILTED RIBBONS
              SliverToBoxAdapter(
                child: Container(
                  color: _cream,
                  height: 118,
                  child: ClipRect(
                    child: Stack(
                      children: [
                        Positioned(
                          left: -24,
                          right: -24,
                          top: 22,
                          child: Transform.rotate(
                            angle: 0.035,
                            child: _Ribbon(
                              color: _blush,
                              textColor: _ink,
                              reverse: true,
                              text:
                                  'Aura Couture  ✦  New Season  ✦  Bespoke  ✦  ',
                            ),
                          ),
                        ),
                        Positioned(
                          left: -24,
                          right: -24,
                          top: 40,
                          child: Transform.rotate(
                            angle: -0.035,
                            child: _Ribbon(
                              color: _ink,
                              textColor: Colors.white,
                              reverse: false,
                              text:
                                  'Scroll Down  ✦  Scroll Down  ✦  Scroll Down  ✦  ',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 3. NEW SEASON FEATURE
              SliverToBoxAdapter(
                child: Container(
                  color: _cream,
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 60),
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final w = c.maxWidth;
                      final bigW = w * 0.74;
                      final bigH = bigW * 1.3;
                      final smW = w * 0.36;
                      final smH = smW * 1.25;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Reveal(
                            scroll: _scrollCtrl,
                            dy: 50,
                            child: SizedBox(
                              height: bigH + 44,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Positioned(
                                    right: -60,
                                    bottom: -20,
                                    child: IgnorePointer(
                                      child: Container(
                                        width: 280,
                                        height: 280,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: RadialGradient(
                                            colors: [
                                              _blush.withValues(alpha: 0.55),
                                              _blush.withValues(alpha: 0.0),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    left: 0,
                                    top: 0,
                                    width: bigW,
                                    height: bigH,
                                    child: _ChainImage(sources: _look(0)),
                                  ),
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    width: smW,
                                    height: smH,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: _cream,
                                          width: 4,
                                        ),
                                      ),
                                      child: _ChainImage(sources: _look(2)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                          _Reveal(
                            scroll: _scrollCtrl,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'NEW SEASON\nCOLLECTION',
                                  style: _thin(
                                    math.min(40.0, w * 0.115),
                                    ls: 1,
                                    h: 1.05,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'Unstitched couture and bespoke tailoring, crafted to move with you.',
                                  style: AuraTheme.bodyMd(
                                    color: _ink.withValues(alpha: 0.75),
                                  ),
                                ),
                                const SizedBox(height: 22),
                                Row(
                                  children: [
                                    _solidBtn(
                                      'LEARN MORE',
                                      widget.onExploreShop,
                                    ),
                                    const Spacer(),
                                    _CircleBadge(anim: _spinCtrl, color: _ink),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),

              // 4. NEW ARRIVALS
              SliverToBoxAdapter(
                child: Container(
                  color: _cream,
                  padding: const EdgeInsets.only(bottom: 56),
                  child: Column(
                    children: [
                      _Reveal(
                        scroll: _scrollCtrl,
                        child: Text(
                          'New Arrivals',
                          textAlign: TextAlign.center,
                          style: _thin(46, ls: 0.5),
                        ),
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        height: 270,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: arrivalCount,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (context, i) {
                            if (products.isEmpty) {
                              return _ArrivalCard(
                                sources: _look(i + 3),
                                title: 'Aura Couture',
                                price: 'COMING SOON',
                                onTap: widget.onExploreShop,
                              );
                            }
                            final p = products[i];
                            return _ArrivalCard(
                              sources: [
                                if (p.imageUrls.isNotEmpty) p.imageUrls.first,
                              ],
                              title: p.name,
                              price: '${AuraFormatters.pkr(p.pricePkr)}',
                              onTap: () => _openProduct(p),
                              onAdd: () => _quickAdd(p),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextButton(
                        onPressed: widget.onExploreShop,
                        child: Text('VIEW ALL ↗', style: _mono(12)),
                      ),
                      if (products.isNotEmpty)
                        Text(
                          'UNSTITCHED STARTING AT ${AuraFormatters.pkr(products.map((p) => p.pricePkr).reduce((a, b) => a < b ? a : b))}',
                          style: _mono(
                            10,
                            color: AuraColors.mutedTaupe,
                            w: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // 5. JUST FOR YOU
              SliverToBoxAdapter(
                child: Container(
                  color: _cream,
                  child: Column(
                    children: [
                      _Reveal(
                        scroll: _scrollCtrl,
                        child: Column(
                          children: [
                            SizedBox(
                              width: 190,
                              height: 62,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    child: Container(
                                      height: 1,
                                      color: _ink.withValues(alpha: 0.5),
                                    ),
                                  ),
                                  Container(
                                    width: 120,
                                    height: 58,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: _cream,
                                      borderRadius: BorderRadius.circular(40),
                                      border: Border.all(
                                        color: _ink.withValues(alpha: 0.6),
                                        width: 0.8,
                                      ),
                                    ),
                                    child: Text(
                                      '0${_editorialStories.length}',
                                      style: _thin(38),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text.rich(
                                  TextSpan(
                                    text: 'Just For ',
                                    style: _thin(56, w: FontWeight.w400),
                                    children: [
                                      TextSpan(
                                        text: 'You',
                                        style: _thin(
                                          56,
                                          color: _crimson,
                                          w: FontWeight.w400,
                                        ),
                                      ),
                                    ],
                                  ),
                                  maxLines: 1,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children:
                              List.generate(_editorialStories.length, (i) {
                            final active = i == _selectedEditIndex;
                            return GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () =>
                                  setState(() => _selectedEditIndex = i),
                              child: Padding(
                                padding: const EdgeInsets.only(right: 22),
                                child: Column(
                                  children: [
                                    Text(
                                      '${_editorialStories[i].num} ${_editorialStories[i].chip.toUpperCase()}',
                                      style: _mono(
                                        11,
                                        color: active
                                            ? _ink
                                            : _ink.withValues(alpha: 0.4),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 300),
                                      curve: Curves.easeOutCubic,
                                      height: 2,
                                      width: active ? 34 : 0,
                                      color: _crimson,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                      const SizedBox(height: 18),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 500),
                        switchInCurve: Curves.easeOutCubic,
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.05, 0),
                              end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
                        ),
                        child: Column(
                          key: ValueKey<int>(_selectedEditIndex),
                          children: [
                            Container(
                              width: double.infinity,
                              color: _panel,
                              padding:
                                  const EdgeInsets.fromLTRB(24, 26, 24, 26),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    story.tag,
                                    style: _mono(
                                      9,
                                      color: _ink.withValues(alpha: 0.6),
                                      w: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    story.chip,
                                    style: _thin(40, ls: 0.5),
                                  ),
                                  const SizedBox(height: 14),
                                  SizedBox(
                                    height: 230,
                                    width: double.infinity,
                                    child: _ChainImage(
                                      sources: _look(7 + _selectedEditIndex),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    story.desc,
                                    style: AuraTheme.bodyMd(
                                      color: _ink.withValues(alpha: 0.75),
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  SizedBox(
                                    width: double.infinity,
                                    child: GestureDetector(
                                      onTap: widget.onExploreShop,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 14,
                                        ),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: _ink,
                                            width: 0.9,
                                          ),
                                        ),
                                        child: Text(
                                          'SHOP COLLECTION',
                                          style: _mono(11),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: widget.onExploreShop,
                              child: SizedBox(
                                height: 440,
                                width: double.infinity,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    _ChainImage(
                                      sources: _look(2 + _selectedEditIndex * 3),
                                    ),
                                    DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.transparent,
                                            Colors.black
                                                .withValues(alpha: 0.6),
                                          ],
                                          stops: const [0.5, 1.0],
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      left: 22,
                                      bottom: 24,
                                      child: Text(
                                        story.headline,
                                        style: _thin(
                                          46,
                                          color: Colors.white,
                                          italic: true,
                                          w: FontWeight.w400,
                                          h: 0.95,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      right: 22,
                                      bottom: 28,
                                      child: Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: story.accent,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 6. FEATURE BOXES
              SliverToBoxAdapter(
                child: Container(
                  color: _cream,
                  padding: const EdgeInsets.fromLTRB(20, 44, 20, 48),
                  child: _Reveal(
                    scroll: _scrollCtrl,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: _ink.withValues(alpha: 0.5),
                          width: 0.8,
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _FeatureCell(
                                  title: '48H',
                                  sub: 'EXPRESS DISPATCH',
                                  right: true,
                                  bottom: true,
                                ),
                              ),
                              Expanded(
                                child: _FeatureCell(
                                  title: '100%',
                                  sub: 'CUSTOM STITCHING',
                                  bottom: true,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: _FeatureCell(
                                  title: '${products.length}+',
                                  sub: 'COUTURE DESIGNS',
                                  right: true,
                                ),
                              ),
                              Expanded(
                                child: _FeatureCell(
                                  title: 'BESPOKE',
                                  sub: 'STUDIO ↗',
                                  onTap: widget.onOpenStitching,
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

              // 7. BLACK FOOTER
              SliverToBoxAdapter(
                child: Container(
                  color: _ink,
                  padding: const EdgeInsets.fromLTRB(24, 56, 24, 130),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Reveal(
                        scroll: _scrollCtrl,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'let\'s design\nyour piece',
                              style: _thin(
                                40,
                                color: Colors.white,
                                w: FontWeight.w300,
                              ),
                            ),
                            const SizedBox(height: 20),
                            _outlineBtn(
                              'START BESPOKE ↗',
                              widget.onOpenStitching,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 44),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 120,
                            height: 150,
                            child: _ChainImage(sources: _look(9)),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'QUICK LINKS',
                                  style: _mono(11, color: Colors.white),
                                ),
                                const SizedBox(height: 14),
                                _FooterLink(
                                  label: 'SHOP',
                                  onTap: widget.onExploreShop,
                                ),
                                _FooterLink(
                                  label: 'BESPOKE STUDIO',
                                  onTap: widget.onOpenStitching,
                                ),
                                _FooterLink(
                                  label: 'MY BAG ($bagCount)',
                                  onTap: widget.onOpenBag,
                                ),
                                _FooterLink(
                                  label: 'MENU',
                                  onTap: widget.onOpenDrawer,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),
                      Divider(
                        height: 1,
                        color: Colors.white.withValues(alpha: 0.25),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        runSpacing: 10,
                        children: [
                          Text(
                            '© AURA WEAR  •  ALL RIGHTS RESERVED',
                            style: _mono(
                              10,
                              color: Colors.white.withValues(alpha: 0.6),
                              w: FontWeight.w500,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _scrollCtrl.animateTo(
                              0,
                              duration: const Duration(milliseconds: 900),
                              curve: Curves.easeOutCubic,
                            ),
                            child: Text(
                              'BACK TO TOP ↑',
                              style: _mono(10, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Floating Glass Pill Header
          AuraGlassPillHeader(
            subtitle: 'Couture Atelier',
            leadingIcon: Icons.menu,
            leadingTooltip: 'Open Atelier Menu',
            onLeadingPressed: widget.onOpenDrawer,
            trailing: AuraBagActionButton(
              count: bagCount,
              onPressed: widget.onOpenBag,
            ),
          ),
        ],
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

/// Fades + slides its child in the first time it scrolls into view.
class _Reveal extends StatefulWidget {
  const _Reveal({
    required this.scroll,
    required this.child,
    this.delay = Duration.zero,
    this.dy = 36,
  });

  final ScrollController scroll;
  final Widget child;
  final Duration delay;
  final double dy;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  );
  late final Animation<double> _curve =
      CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    widget.scroll.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (_shown || !mounted) return;
    final ro = context.findRenderObject();
    if (ro is! RenderBox || !ro.attached || !ro.hasSize) return;
    final top = ro.localToGlobal(Offset.zero).dy;
    final h = MediaQuery.sizeOf(context).height;
    if (top < h * 0.92) {
      _shown = true;
      widget.scroll.removeListener(_check);
      if (top < -40) {
        _c.value = 1;
      } else {
        Future<void>.delayed(widget.delay, () {
          if (mounted) _c.forward();
        });
      }
    }
  }

  @override
  void dispose() {
    widget.scroll.removeListener(_check);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _curve.value,
        child: Transform.translate(
          offset: Offset(0, (1 - _curve.value) * widget.dy),
          child: child,
        ),
      ),
    );
  }
}

/// Endlessly scrolling text; [reverse] flips the direction.
class _Marquee extends StatefulWidget {
  const _Marquee({
    required this.text,
    required this.style,
    this.reverse = false,
    this.seconds = 20,
  });

  final String text;
  final TextStyle style;
  final bool reverse;
  final int seconds;

  @override
  State<_Marquee> createState() => _MarqueeState();
}

class _MarqueeState extends State<_Marquee>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(seconds: widget.seconds),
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
      height: 46,
      color: color,
      child: _Marquee(
        text: text,
        reverse: reverse,
        seconds: 24,
        style: AuraTheme.displayLg(color: textColor, italic: true).copyWith(
          fontSize: 22,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

/// Rotating circular text badge with a sparkle in the middle.
class _CircleBadge extends StatelessWidget {
  const _CircleBadge({required this.anim, required this.color});

  final Animation<double> anim;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 88,
      height: 88,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: anim,
            builder: (context, child) => Transform.rotate(
              angle: anim.value * 2 * math.pi,
              child: child,
            ),
            child: CustomPaint(
              size: const Size(88, 88),
              painter: _CircleTextPainter('NEW LOOKING • NEW LOOKING • ', color),
            ),
          ),
          Text('✦', style: TextStyle(fontSize: 20, color: color)),
        ],
      ),
    );
  }
}

class _CircleTextPainter extends CustomPainter {
  _CircleTextPainter(this.text, this.color);

  final String text;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final chars = text.split('');
    final n = chars.length;
    final r = size.width / 2 - 9;
    for (var i = 0; i < n; i++) {
      final tp = TextPainter(
        text: TextSpan(
          text: chars[i],
          style: TextStyle(
            fontSize: 8.5,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.save();
      canvas.translate(size.width / 2, size.height / 2);
      canvas.rotate(2 * math.pi * i / n);
      tp.paint(canvas, Offset(-tp.width / 2, -r - tp.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _CircleTextPainter old) =>
      old.text != text || old.color != color;
}

class _ArrivalCard extends StatelessWidget {
  const _ArrivalCard({
    required this.sources,
    required this.title,
    required this.price,
    required this.onTap,
    this.onAdd,
  });

  final List<String> sources;
  final String title;
  final String price;
  final VoidCallback onTap;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 158,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _ChainImage(sources: sources),
            Positioned(
              left: 6,
              right: 6,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
                color: Colors.white.withValues(alpha: 0.93),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AuraTheme.displayLg(
                              color: const Color(0xFF111010),
                            ).copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            price,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AuraTheme.monoMd(
                              color: const Color(0xFF111010),
                              size: 10,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (onAdd != null)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onAdd,
                        child: const Padding(
                          padding: EdgeInsets.all(7),
                          child: Icon(
                            Icons.shopping_bag_outlined,
                            size: 18,
                            color: Color(0xFF111010),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureCell extends StatelessWidget {
  const _FeatureCell({
    required this.title,
    required this.sub,
    this.right = false,
    this.bottom = false,
    this.onTap,
  });

  final String title;
  final String sub;
  final bool right;
  final bool bottom;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final line = BorderSide(
      color: const Color(0xFF111010).withValues(alpha: 0.5),
      width: 0.8,
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 104,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          border: Border(
            right: right ? line : BorderSide.none,
            bottom: bottom ? line : BorderSide.none,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: AuraTheme.displayLg(color: const Color(0xFF111010))
                  .copyWith(fontSize: 28, fontWeight: FontWeight.w300),
            ),
            const SizedBox(height: 6),
            Text(
              sub,
              textAlign: TextAlign.center,
              style: AuraTheme.monoMd(
                color: const Color(0xFF111010).withValues(alpha: 0.7),
                size: 9,
                weight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Text(
          label,
          style: AuraTheme.monoMd(
            color: Colors.white.withValues(alpha: 0.6),
            size: 11,
            weight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}