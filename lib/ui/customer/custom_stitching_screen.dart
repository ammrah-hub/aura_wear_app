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
  final _formKey = GlobalKey<FormState>();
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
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

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuraAppState>();

    return Stack(
      children: [
        Form(
          key: _formKey,
          child: CustomScrollView(
            slivers: [
              // Hero with curved silk divider
              SliverToBoxAdapter(
                child: ClipPath(
                  clipper: SilkWaveClipper(),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(22, 108, 22, 46),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AuraColors.espressoCharcoal,
                          Color(0xFF472529),
                        ],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AuraColors.warmIvory.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(AuraRadii.pill),
                            border: Border.all(
                              color: AuraColors.champagneGold
                                  .withValues(alpha: 0.45),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.design_services_outlined,
                                size: 14,
                                color: AuraColors.champagneBeige,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'PERSONAL ATELIER',
                                style: AuraTheme.labelSm(
                                  color: AuraColors.warmIvory,
                                ).copyWith(letterSpacing: 1.3),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text.rich(
                          TextSpan(
                            text: 'Designed Around ',
                            style: AuraTheme.displayLg(
                              color: AuraColors.warmIvory,
                            ),
                            children: [
                              TextSpan(
                                text: 'You',
                                style: AuraTheme.displayLg(
                                  color: AuraColors.champagneBeige,
                                  italic: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Your vision, our craftsmanship.',
                          style: AuraTheme.bodyLg(
                            color: AuraColors.champagneBeige,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AuraSpacing.pageMargin,
                  AuraSpacing.md,
                  AuraSpacing.pageMargin,
                  115,
                ),
                sliver: SliverList.list(
                  children: [
                    // STEP 01: Outfit
                    _stepHeader('STEP 01 • SILHOUETTE', 'Choose Your Outfit', _outfit),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _outfits.map((entry) {
                          final selected = _outfit == entry.$1;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              avatar: Icon(
                                entry.$2,
                                size: 16,
                                color: selected
                                    ? AuraColors.warmIvory
                                    : AuraColors.primary,
                              ),
                              label: Text(entry.$1),
                              selected: selected,
                              showCheckmark: false,
                              selectedColor: AuraColors.primary,
                              backgroundColor: AuraColors.surfaceContainerLowest,
                              labelStyle: AuraTheme.labelLg(
                                color: selected
                                    ? AuraColors.warmIvory
                                    : AuraColors.onSurface,
                              ).copyWith(fontSize: 12),
                              shape: const StadiumBorder(),
                              onSelected: (_) =>
                                  setState(() => _outfit = entry.$1),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: AuraSpacing.lg),

                    // STEP 02: Fabric
                    _stepHeader('STEP 02 • TEXTILE', 'Select Your Fabric', _fabric),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 112,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _fabrics.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (_, i) {
                          final item = _fabrics[i];
                          final active = _fabric == item.$1;
                          return InkWell(
                            borderRadius: BorderRadius.circular(AuraRadii.card),
                            onTap: () => setState(() => _fabric = item.$1),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: 118,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: active
                                    ? AuraColors.primary
                                    : AuraColors.surfaceContainerLowest,
                                borderRadius:
                                    BorderRadius.circular(AuraRadii.card),
                                border: Border.all(
                                  color: active
                                      ? AuraColors.primary
                                      : AuraColors.champagneGold
                                          .withValues(alpha: 0.4),
                                  width: active ? 2 : 1,
                                ),
                                boxShadow: AuraShadows.silkCardDepth,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Icon(
                                    Icons.texture_outlined,
                                    color: active
                                        ? AuraColors.champagneBeige
                                        : AuraColors.primary,
                                  ),
                                  const Spacer(),
                                  Text(
                                    item.$1,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AuraTheme.titleMd(
                                      color: active
                                          ? AuraColors.warmIvory
                                          : AuraColors.onSurface,
                                    ).copyWith(fontSize: 13),
                                  ),
                                  Text(
                                    item.$2,
                                    style: AuraTheme.labelSm(
                                      color: active
                                          ? AuraColors.champagneBeige
                                          : AuraColors.mutedTaupe,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: AuraSpacing.lg),

                    // STEP 03: Detailing
                    _stepHeader(
                      'STEP 03 • DETAILING',
                      'Customize Your Design',
                      _neckline,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AuraColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(AuraRadii.xl),
                        boxShadow: AuraShadows.silkCardDepth,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _choiceGroup(
                            'NECKLINE STYLE',
                            _necklines,
                            _neckline,
                            (v) => setState(() => _neckline = v),
                          ),
                          const Divider(height: 24),
                          _choiceGroup(
                            'SLEEVE STYLE',
                            _sleeves,
                            _sleeveStyle,
                            (v) => setState(() => _sleeveStyle = v),
                          ),
                          const Divider(height: 24),
                          _choiceGroup(
                            'EMBROIDERY',
                            _embroideries,
                            _embroidery,
                            (v) => setState(() => _embroidery = v),
                          ),
                          const Divider(height: 24),
                          Row(
                            children: [
                              Text(
                                'SHADE',
                                style: AuraTheme.labelSm(
                                  color: AuraColors.onSurfaceVariant,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                _shades[_shadeIndex].$1,
                                style: AuraTheme.monoMd(
                                  color: AuraColors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 12,
                            children: List.generate(_shades.length, (i) {
                              final active = i == _shadeIndex;
                              return GestureDetector(
                                onTap: () => setState(() => _shadeIndex = i),
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: active
                                          ? AuraColors.primary
                                          : AuraColors.outlineVariant,
                                      width: active ? 2 : 1,
                                    ),
                                  ),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(_shades[i].$2),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AuraSpacing.lg),

                    // STEP 04: Precision Fit Measurements
                    _stepHeader(
                      'STEP 04 • PRECISION FIT',
                      'Measurements',
                      'Inches (in)',
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AuraColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(AuraRadii.xl),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(child: _measureField('BUST', _bustCtrl)),
                              const SizedBox(width: 10),
                              Expanded(child: _measureField('WAIST', _waistCtrl)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(child: _measureField('HIPS', _hipsCtrl)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _measureField('SHOULDER', _shoulderCtrl),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child:
                                    _measureField('SLEEVE LENGTH', _sleeveCtrl),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child:
                                    _measureField('SHIRT LENGTH', _shirtCtrl),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _measureField('TROUSER LENGTH', _trouserCtrl),
                          const SizedBox(height: 6),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            value: _saveToProfile,
                            activeColor: AuraColors.primary,
                            title: Text(
                              'Save measurements to my profile',
                              style: AuraTheme.bodyMd(
                                color: AuraColors.onSurface,
                              ),
                            ),
                            onChanged: (v) =>
                                setState(() => _saveToProfile = v ?? true),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AuraSpacing.lg),

                    // Reference Photo Upload
                    InkWell(
                      borderRadius: BorderRadius.circular(AuraRadii.xl),
                      onTap: _pickReferenceImage,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AuraColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(AuraRadii.xl),
                          border: Border.all(
                            color: AuraColors.champagneGold,
                            width: 1.5,
                          ),
                        ),
                        child: _referenceImagePath.isEmpty
                            ? Column(
                                children: [
                                  const CircleAvatar(
                                    radius: 26,
                                    backgroundColor: AuraColors.champagneBeige,
                                    child: Icon(
                                      Icons.add_photo_alternate_outlined,
                                      color: AuraColors.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Attach Inspiration Photo',
                                    style: AuraTheme.titleMd(),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Tap to upload a sketch, heirloom motif, or silhouette reference',
                                    textAlign: TextAlign.center,
                                    style: AuraTheme.bodyMd(),
                                  ),
                                ],
                              )
                            : Row(
                                children: [
                                  SizedBox(
                                    width: 72,
                                    height: 92,
                                    child: AuraImage(
                                      imageUrl: _referenceImagePath,
                                      borderRadius: BorderRadius.circular(
                                        AuraRadii.card,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Reference Attached',
                                          style: AuraTheme.titleMd(),
                                        ),
                                        Text(
                                          'Tap to replace inspiration photo',
                                          style: AuraTheme.bodyMd(),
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
                    const SizedBox(height: AuraSpacing.md),

                    Text(
                      'ADDITIONAL INSTRUCTIONS',
                      style: AuraTheme.labelSm(color: AuraColors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _instructionsController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText:
                            'Share dupatta edging preferences, lining notes, or occasion date...',
                      ),
                    ),
                    const SizedBox(height: AuraSpacing.lg),

                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: state.isBusy ? null : _submit,
                        icon: const Icon(Icons.auto_awesome_outlined),
                        label: const Text('REQUEST MY DESIGN'),
                      ),
                    ),
                  ],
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
    );
  }

  Widget _stepHeader(String eyebrow, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow,
                style: AuraTheme.labelSm(color: AuraColors.mutedTaupe)
                    .copyWith(letterSpacing: 1.3),
              ),
              Text(title, style: AuraTheme.headlineMd()),
            ],
          ),
        ),
        Text(
          value,
          style: AuraTheme.monoMd(color: AuraColors.primary),
        ),
      ],
    );
  }

  Widget _choiceGroup(
    String label,
    List<String> options,
    String current,
    ValueChanged<String> onSelected,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: AuraTheme.labelSm(color: AuraColors.onSurfaceVariant),
            ),
            const Spacer(),
            Text(current, style: AuraTheme.monoMd(color: AuraColors.primary)),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((opt) {
            final selected = opt == current;
            return ChoiceChip(
              label: Text(opt),
              selected: selected,
              showCheckmark: false,
              selectedColor: AuraColors.primary,
              backgroundColor: AuraColors.surfaceContainerLow,
              labelStyle: AuraTheme.labelLg(
                color: selected ? AuraColors.warmIvory : AuraColors.onSurface,
              ).copyWith(fontSize: 12),
              shape: const StadiumBorder(),
              onSelected: (_) => onSelected(opt),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _measureField(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: AuraTheme.monoMd(size: 14, weight: FontWeight.w600),
      validator: (v) => AuraValidators.positiveNumber(v, label.toLowerCase()),
      decoration: InputDecoration(
        labelText: label,
        suffixText: 'in',
      ),
    );
  }
}
