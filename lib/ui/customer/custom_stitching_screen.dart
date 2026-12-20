import 'dart:async';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/aura_colors.dart';
import '../../../core/theme/aura_theme.dart';
import '../../../core/utils/aura_validators.dart';
import '../../../core/widgets/aura_chrome.dart';
import '../../../core/widgets/aura_image.dart';
import '../../../data/models/app_user.dart';
import '../../../view_models/aura_app_state.dart';
import 'customer_subpages.dart';

class CustomStitchingScreen extends StatefulWidget {
  const CustomStitchingScreen({
    super.key,
    required this.onOpenBag,
    required this.onOpenDrawer,
  });

  final VoidCallback onOpenBag;
  final VoidCallback onOpenDrawer;

  @override
  State<CustomStitchingScreen> createState() => _CustomStitchingScreenState();
}

class _CustomStitchingScreenState extends State<CustomStitchingScreen> {
  // ---- Palette (UI only) ----
  static const Color _ivory = Color(0xFFFAF7F2);
  static const Color _noir = Color(0xFF0C0B0B);
  static const Color _crimson = Color(0xFF9E111E);
  static const Color _gold = Color(0xFFD4AF37);

  final _formKey = GlobalKey<FormState>();
  final _scroll = ScrollController();
  final _instructionsController = TextEditingController();
  late final TextEditingController _bustCtrl;
  late final TextEditingController _waistCtrl;
  late final TextEditingController _hipsCtrl;
  late final TextEditingController _shoulderCtrl;
  late final TextEditingController _sleeveCtrl;
  late final TextEditingController _shirtCtrl;
  late final TextEditingController _trouserCtrl;

  String _outfit = '3-Piece Suit';
  String _fabric = 'Pure Raw Silk';
  String _neckline = 'Sweetheart';
  String _sleeveStyle = 'Bell Flared';
  String _embroidery = 'Zardozi Gold';
  int _shadeIndex = 0;
  bool _saveToProfile = true;
  String _referenceImagePath = '';

  // UI only: 0 = silhouette & fabric, 1 = fit, 2 = review.
  int _step = 0;

  static const _stepNames = ['SILHOUETTE', 'FIT', 'REVIEW'];

  static const _outfits = [
    ('Kurta', Icons.checkroom_outlined),
    ('2-Piece Suit', Icons.checkroom),
    ('3-Piece Suit', Icons.auto_awesome_outlined),
    ('Maxi', Icons.woman_outlined),
    ('Lehenga', Icons.diamond_outlined),
  ];

  static const _fabrics = [
    ('Pure Raw Silk', 'Luminous'),
    ('Crinkled Chiffon', 'Flowing'),
    ('Combed Lawn', 'Breathable'),
    ('Silk Organza', 'Sheer'),
    ('Micro Velvet', 'Regal'),
  ];

  // UI only: swatch colours, same order as [_fabrics].
  static const _fabricSwatches = [
    [Color(0xFFE9CB63), Color(0xFFB8922A)],
    [Color(0xFFF6D7CE), Color(0xFFE5AFA2)],
    [Color(0xFFF4EDE0), Color(0xFFD9CBB4)],
    [Color(0xFFFFFFFF), Color(0xFFE3DDD6)],
    [Color(0xFF8E2230), Color(0xFF4A0E16)],
  ];

  static const _necklines = [
    'Boat Neck',
    'Sweetheart',
    'V-Plunge',
    'Keyhole',
    'Mandarin',
  ];

  static const _sleeves = [
    'Churidar',
    'Bell Flared',
    'Sheer Cape',
    'Straight 3/4',
  ];

  static const _embroideries = [
    'Zardozi Gold',
    'Resham Floral',
    'Dabka & Pearl',
    'Minimal Gota',
  ];

  static const _shades = [
    ('Deep Burgundy', 0xFF633C40),
    ('Warm Ivory', 0xFFF8F4EE),
    ('Champagne Beige', 0xFFE9DED2),
    ('Muted Taupe', 0xFFA88B78),
    ('Espresso Charcoal', 0xFF282522),
  ];

  @override
  void initState() {
    super.initState();
    final m = context.read<AuraAppState>().currentUser?.measurements ??
        const BodyMeasurements();
    _bustCtrl = TextEditingController(text: m.bust.toString());
    _waistCtrl = TextEditingController(text: m.waist.toString());
    _hipsCtrl = TextEditingController(text: m.hips.toString());
    _shoulderCtrl = TextEditingController(text: m.shoulder.toString());
    _sleeveCtrl = TextEditingController(text: m.sleeveLength.toString());
    _shirtCtrl = TextEditingController(text: m.shirtLength.toString());
    _trouserCtrl = TextEditingController(text: m.trouserLength.toString());
  }

  @override
  void dispose() {
    _scroll.dispose();
    _instructionsController.dispose();
    _bustCtrl.dispose();
    _waistCtrl.dispose();
    _hipsCtrl.dispose();
    _shoulderCtrl.dispose();
    _sleeveCtrl.dispose();
    _shirtCtrl.dispose();
    _trouserCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickReferenceImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (picked != null && mounted) {
        setState(() => _referenceImagePath = picked.path);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open gallery on this device.')),
      );
    }
  }

  // UI helper: true when every measurement passes the same validator the
  // fields use (needed because the fields are only mounted on the Fit step).
  bool _measurementsOk() {
    final entries = <(TextEditingController, String)>[
      (_bustCtrl, 'bust'),
      (_waistCtrl, 'waist'),
      (_hipsCtrl, 'hips'),
      (_shoulderCtrl, 'shoulder'),
      (_sleeveCtrl, 'sleeve length'),
      (_shirtCtrl, 'shirt length'),
      (_trouserCtrl, 'trouser length'),
    ];
    for (final e in entries) {
      if (AuraValidators.positiveNumber(e.$1.text, e.$2) != null) return false;
    }
    return true;
  }

  void _goTo(int target) {
    if (target == _step) return;
    var next = target;
    if (next >= 2) {
      if (_step == 1) {
        if (!_formKey.currentState!.validate()) return;
      } else if (!_measurementsOk()) {
        next = 1;
      }
    }
    setState(() => _step = next);
    if (_scroll.hasClients) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_measurementsOk()) {
      _goTo(1);
      return;
    }
    final measurements = BodyMeasurements(
      bust: double.parse(_bustCtrl.text.trim()),
      waist: double.parse(_waistCtrl.text.trim()),
      hips: double.parse(_hipsCtrl.text.trim()),
      shoulder: double.parse(_shoulderCtrl.text.trim()),
      sleeveLength: double.parse(_sleeveCtrl.text.trim()),
      shirtLength: double.parse(_shirtCtrl.text.trim()),
      trouserLength: double.parse(_trouserCtrl.text.trim()),
    );

    final state = context.read<AuraAppState>();
    if (_saveToProfile) {
      await state.updateMeasurements(measurements);
    }

    final req = await state.submitCustomRequest(
      outfitType: _outfit,
      fabric: _fabric,
      neckline: _neckline,
      sleeveStyle: _sleeveStyle,
      embroidery: _embroidery,
      colorName: _shades[_shadeIndex].$1,
      colorHex: _shades[_shadeIndex].$2,
      measurements: measurements,
      referenceImageUrl: _referenceImagePath,
      instructions: _instructionsController.text,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Bespoke request ${req.requestCode} sent to Atelier'),
      ),
    );
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => const CustomerRequestsScreen(),
      ),
    );
  }

  // ---------- small style helpers ----------
  TextStyle _serif(
    double size, {
    Color? color,
    bool italic = false,
    FontWeight w = FontWeight.w300,
    double h = 1.05,
  }) =>
      AuraTheme.displayLg(color: color ?? _noir, italic: italic).copyWith(
        fontSize: size,
        fontWeight: w,
        height: h,
      );

  TextStyle _mono(double size, {Color? color, FontWeight w = FontWeight.w600}) =>
      AuraTheme.monoMd(color: color ?? _noir, size: size, weight: w);

  BoxBorder _hair({double alpha = 0.8}) =>
      Border.all(color: _gold.withValues(alpha: alpha), width: 0.9);

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuraAppState>();

    return ColoredBox(
      color: _ivory,
      child: Stack(
        children: [
          Form(
            key: _formKey,
            child: CustomScrollView(
              controller: _scroll,
              physics: const BouncingScrollPhysics(),
              slivers: [
                // ---------- HEADING ----------
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 90, 20, 0),
                    child: _Appear(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                  color: _crimson,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text('PERSONAL ATELIER', style: _mono(10)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text.rich(
                            TextSpan(
                              text: 'Designed\nAround ',
                              style: _serif(44),
                              children: [
                                TextSpan(
                                  text: 'You',
                                  style: _serif(
                                    44,
                                    color: _crimson,
                                    italic: true,
                                    w: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // ---------- STEPPER ----------
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                    child: _Appear(
                      delay: const Duration(milliseconds: 100),
                      child: Row(
                        children: List.generate(_stepNames.length, (i) {
                          final reached = i <= _step;
                          final current = i == _step;
                          return Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _goTo(i),
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: i == _stepNames.length - 1 ? 0 : 8,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 350),
                                      curve: Curves.easeOutCubic,
                                      height: 2,
                                      color: reached
                                          ? _crimson
                                          : _gold.withValues(alpha: 0.45),
                                    ),
                                    const SizedBox(height: 8),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: AnimatedDefaultTextStyle(
                                        duration:
                                            const Duration(milliseconds: 300),
                                        style: _mono(
                                          9,
                                          color: current
                                              ? _noir
                                              : _noir.withValues(alpha: 0.4),
                                        ),
                                        child: Text(
                                          '0${i + 1}  ${_stepNames[i]}',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ),

                // ---------- STEP BODY ----------
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 115),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 420),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      layoutBuilder: (current, previous) => Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          ...previous,
                          if (current != null) current,
                        ],
                      ),
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.04),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        ),
                      ),
                      child: KeyedSubtree(
                        key: ValueKey<int>(_step),
                        child: switch (_step) {
                          0 => _silhouetteStep(),
                          1 => _fitStep(),
                          _ => _reviewStep(state),
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SafeArea(
            bottom: false,
            child: AuraGlassPillHeader(
              subtitle: 'Bespoke Studio',
              leadingIcon: Icons.menu,
              leadingTooltip: 'Open Menu',
              onLeadingPressed: widget.onOpenDrawer,
              trailing: AuraBagActionButton(
                count: state.bagItemCount,
                onPressed: widget.onOpenBag,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // STEP 1 — Silhouette & fabric
  // =========================================================================
  Widget _silhouetteStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Choose your silhouette'),
        const SizedBox(height: 16),
        SizedBox(
          height: 132,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: _outfits.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final entry = _outfits[i];
              final selected = _outfit == entry.$1;
              return _Appear(
                delay: Duration(milliseconds: 60 * i),
                dy: 20,
                child: GestureDetector(
                  onTap: () => setState(() => _outfit = entry.$1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    width: 108,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: selected ? _noir : Colors.white,
                      border: Border.all(
                        color: selected ? _noir : _gold.withValues(alpha: 0.8),
                        width: 0.9,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '0${i + 1}',
                          style: _mono(
                            9,
                            color: selected ? _gold : AuraColors.mutedTaupe,
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          entry.$2,
                          size: 30,
                          color: selected ? _gold : _crimson,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          entry.$1,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: _serif(
                            15,
                            color: selected ? _ivory : _noir,
                            w: FontWeight.w400,
                            h: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 32),

        _sectionTitle('Select your fabric'),
        const SizedBox(height: 16),
        SizedBox(
          height: 168,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: _fabrics.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final item = _fabrics[i];
              final active = _fabric == item.$1;
              final sw = _fabricSwatches[i];
              return _Appear(
                delay: Duration(milliseconds: 60 * i),
                dy: 20,
                child: GestureDetector(
                  onTap: () => setState(() => _fabric = item.$1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    width: 132,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                        color: active ? _crimson : _gold.withValues(alpha: 0.6),
                        width: active ? 1.6 : 0.9,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: sw,
                              ),
                            ),
                            child: Align(
                              alignment: Alignment.topRight,
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 220),
                                opacity: active ? 1 : 0,
                                child: Container(
                                  margin: const EdgeInsets.all(6),
                                  width: 20,
                                  height: 20,
                                  decoration: const BoxDecoration(
                                    color: _crimson,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            item.$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _serif(14, w: FontWeight.w400, h: 1.1),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
                          child: Text(
                            item.$2.toUpperCase(),
                            style: _mono(8, color: AuraColors.mutedTaupe),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 32),

        _sectionTitle('Finishing touches'),
        const SizedBox(height: 16),
        _pillGroup('NECKLINE', _necklines, _neckline,
            (v) => setState(() => _neckline = v)),
        const SizedBox(height: 16),
        _pillGroup('SLEEVE', _sleeves, _sleeveStyle,
            (v) => setState(() => _sleeveStyle = v)),
        const SizedBox(height: 16),
        _pillGroup('EMBROIDERY', _embroideries, _embroidery,
            (v) => setState(() => _embroidery = v)),
        const SizedBox(height: 18),
        Row(
          children: [
            Text(
              'SHADE',
              style: _mono(9, color: _noir.withValues(alpha: 0.6)),
            ),
            const Spacer(),
            Flexible(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Text(
                  _shades[_shadeIndex].$1.toUpperCase(),
                  key: ValueKey<int>(_shadeIndex),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _mono(10, color: _crimson),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: List.generate(_shades.length, (i) {
            final active = i == _shadeIndex;
            return GestureDetector(
              onTap: () => setState(() => _shadeIndex = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                width: 40,
                height: 40,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: active ? _noir : _gold.withValues(alpha: 0.5),
                    width: active ? 1.6 : 0.9,
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(_shades[i].$2),
                    border: Border.all(
                      color: _noir.withValues(alpha: 0.08),
                      width: 0.6,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 32),
        _primaryButton('CONTINUE  →', () => _goTo(1)),
      ],
    );
  }

  // =========================================================================
  // STEP 2 — Fit (2x2 measurement grids)
  // =========================================================================
  Widget _fitStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: _sectionTitle('Your measurements')),
            Text('INCHES', style: _mono(9, color: AuraColors.mutedTaupe)),
          ],
        ),
        const SizedBox(height: 18),
        Text('BODY', style: _mono(9, color: _crimson)),
        const SizedBox(height: 10),
        _gridRow(
          _measureField('BUST', _bustCtrl),
          _measureField('WAIST', _waistCtrl),
        ),
        const SizedBox(height: 12),
        _gridRow(
          _measureField('HIPS', _hipsCtrl),
          _measureField('SHOULDER', _shoulderCtrl),
        ),
        const SizedBox(height: 26),
        Text('LENGTH', style: _mono(9, color: _crimson)),
        const SizedBox(height: 10),
        _gridRow(
          _measureField('SLEEVE', _sleeveCtrl, validatorName: 'sleeve length'),
          _measureField('SHIRT', _shirtCtrl, validatorName: 'shirt length'),
        ),
        const SizedBox(height: 12),
        _gridRow(
          _measureField('TROUSER', _trouserCtrl, validatorName: 'trouser length'),
          _saveTile(),
        ),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(child: _ghostButton('←  BACK', () => _goTo(0))),
            const SizedBox(width: 12),
            Expanded(flex: 2, child: _primaryButton('REVIEW  →', () => _goTo(2))),
          ],
        ),
      ],
    );
  }

  // =========================================================================
  // STEP 3 — Review & request
  // =========================================================================
  Widget _reviewStep(AuraAppState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: _sectionTitle('Your design')),
            GestureDetector(
              onTap: () => _goTo(0),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text('EDIT', style: _mono(10, color: _crimson)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(color: Colors.white, border: _hair()),
          child: Column(
            children: [
              _summaryRow(
                _summaryCell('OUTFIT', _outfit),
                _summaryCell('FABRIC', _fabric),
              ),
              _summaryDivider(),
              _summaryRow(
                _summaryCell('NECKLINE', _neckline),
                _summaryCell('SLEEVE', _sleeveStyle),
              ),
              _summaryDivider(),
              _summaryRow(
                _summaryCell('EMBROIDERY', _embroidery),
                _summaryCell(
                  'SHADE',
                  _shades[_shadeIndex].$1,
                  dot: Color(_shades[_shadeIndex].$2),
                ),
              ),
              _summaryDivider(),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Text(
                      'FIT',
                      style: _mono(9, color: AuraColors.mutedTaupe),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'B ${_bustCtrl.text}  ·  W ${_waistCtrl.text}  ·  H ${_hipsCtrl.text}  ·  S ${_shoulderCtrl.text}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _mono(10),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _goTo(1),
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text('EDIT', style: _mono(9, color: _crimson)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Optional reference photo (compact)
        GestureDetector(
          onTap: _pickReferenceImage,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              border: _hair(),
            ),
            child: _referenceImagePath.isEmpty
                ? Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: _noir,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add_photo_alternate_outlined,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Add an inspiration photo',
                              style: _serif(17, w: FontWeight.w400),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'OPTIONAL',
                              style: _mono(9, color: AuraColors.mutedTaupe),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      SizedBox(
                        width: 56,
                        height: 72,
                        child: AuraImage(
                          imageUrl: _referenceImagePath,
                          borderRadius: BorderRadius.zero,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Reference attached',
                              style: _serif(17, w: FontWeight.w400),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'TAP TO REPLACE',
                              style: _mono(9, color: AuraColors.mutedTaupe),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove reference',
                        icon: const Icon(Icons.close),
                        onPressed: () =>
                            setState(() => _referenceImagePath = ''),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 20),

        Text('NOTES', style: _mono(9, color: _noir.withValues(alpha: 0.6))),
        const SizedBox(height: 6),
        TextFormField(
          controller: _instructionsController,
          maxLines: 2,
          cursorColor: _crimson,
          decoration: _boxDecoration(hint: 'Occasion date, lining, dupatta edge…'),
        ),
        const SizedBox(height: 28),

        SizedBox(
          width: double.infinity,
          height: 58,
          child: FilledButton.icon(
            onPressed: state.isBusy ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: _crimson,
              foregroundColor: Colors.white,
              disabledBackgroundColor: _crimson.withValues(alpha: 0.5),
              disabledForegroundColor: Colors.white,
              shape: const RoundedRectangleBorder(),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                letterSpacing: 2.2,
                fontSize: 14,
              ),
            ),
            icon: const Icon(Icons.auto_awesome_outlined),
            label: const Text('REQUEST MY DESIGN'),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: _ghostButton('←  BACK TO FIT', () => _goTo(1)),
        ),
      ],
    );
  }

  // =========================================================================
  // UI pieces
  // =========================================================================
  Widget _sectionTitle(String text) => Text(
        text,
        style: _serif(26, w: FontWeight.w300, h: 1.1),
      );

  Widget _primaryButton(String label, VoidCallback onTap) => SizedBox(
        width: double.infinity,
        height: 54,
        child: FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            backgroundColor: _noir,
            foregroundColor: Colors.white,
            shape: const RoundedRectangleBorder(),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
              fontSize: 13,
            ),
          ),
          child: Text(label),
        ),
      );

  Widget _ghostButton(String label, VoidCallback onTap) => SizedBox(
        height: 54,
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            foregroundColor: _noir,
            side: BorderSide(color: _gold.withValues(alpha: 0.9), width: 0.9),
            shape: const RoundedRectangleBorder(),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              letterSpacing: 1.6,
              fontSize: 12,
            ),
          ),
          child: Text(label),
        ),
      );

  Widget _pillGroup(
    String label,
    List<String> options,
    String current,
    ValueChanged<String> onSelected,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: _mono(9, color: _noir.withValues(alpha: 0.6))),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: options.map((opt) {
              final selected = opt == current;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => onSelected(opt),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? _noir : Colors.transparent,
                      border: Border.all(
                        color: selected ? _noir : _gold.withValues(alpha: 0.85),
                        width: 0.9,
                      ),
                    ),
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 260),
                      style: AuraTheme.labelLg(
                        color: selected ? _ivory : _noir,
                      ).copyWith(fontSize: 12),
                      child: Text(opt),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _gridRow(Widget a, Widget b) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: a),
          const SizedBox(width: 12),
          Expanded(child: b),
        ],
      );

  Widget _saveTile() {
    return GestureDetector(
      onTap: () => setState(() => _saveToProfile = !_saveToProfile),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: _saveToProfile ? _noir : Colors.white,
          border: Border.all(
            color: _saveToProfile ? _noir : _gold.withValues(alpha: 0.8),
            width: 0.9,
          ),
        ),
        child: Row(
          children: [
            Icon(
              _saveToProfile ? Icons.check_box : Icons.check_box_outline_blank,
              size: 20,
              color: _saveToProfile ? _gold : _noir,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'SAVE TO PROFILE',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: _mono(9, color: _saveToProfile ? _ivory : _noir),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(Widget a, Widget b) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: a),
            Container(width: 0.9, color: _gold.withValues(alpha: 0.5)),
            Expanded(child: b),
          ],
        ),
      );

  Widget _summaryDivider() =>
      Container(height: 0.9, color: _gold.withValues(alpha: 0.5));

  Widget _summaryCell(String label, String value, {Color? dot}) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: _mono(8, color: AuraColors.mutedTaupe)),
          const SizedBox(height: 5),
          Row(
            children: [
              if (dot != null) ...[
                Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: dot,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _noir.withValues(alpha: 0.25),
                      width: 0.6,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _serif(15, w: FontWeight.w400, h: 1.15),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  InputDecoration _boxDecoration({String? hint, String? label, String? suffix}) {
    OutlineInputBorder b(Color c, double w) => OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: c, width: w),
        );
    return InputDecoration(
      hintText: hint,
      hintStyle: AuraTheme.bodyMd(color: _noir.withValues(alpha: 0.4)),
      labelText: label,
      labelStyle: _mono(10, color: _noir.withValues(alpha: 0.6)),
      floatingLabelStyle: _mono(10, color: _noir),
      suffixText: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: b(_gold.withValues(alpha: 0.8), 0.9),
      enabledBorder: b(_gold.withValues(alpha: 0.8), 0.9),
      focusedBorder: b(_noir, 1.4),
      errorBorder: b(_crimson, 1.2),
      focusedErrorBorder: b(_crimson, 1.6),
    );
  }

  Widget _measureField(
    String label,
    TextEditingController controller, {
    String? validatorName,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: AuraTheme.monoMd(size: 14, weight: FontWeight.w600, color: _noir),
      cursorColor: _crimson,
      validator: (v) => AuraValidators.positiveNumber(
        v,
        (validatorName ?? label).toLowerCase(),
      ),
      decoration: _boxDecoration(label: label, suffix: 'in'),
    );
  }
}

// ===========================================================================
// Reusable UI pieces
// ===========================================================================

/// Fade + upward slide that plays when the widget first appears;
/// [delay] staggers neighbouring items.
class _Appear extends StatefulWidget {
  const _Appear({
    required this.child,
    this.delay = Duration.zero,
    this.dy = 28,
  });

  final Widget child;
  final Duration delay;
  final double dy;

  @override
  State<_Appear> createState() => _AppearState();
}

class _AppearState extends State<_Appear> {
  bool _on = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.delay, () {
      if (mounted) setState(() => _on = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: _on ? 1 : 0),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, widget.dy * (1 - v)),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}