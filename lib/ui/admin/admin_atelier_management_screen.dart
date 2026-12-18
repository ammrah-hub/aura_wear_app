import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/aura_colors.dart';
import '../../../core/theme/aura_theme.dart';
import '../../../core/utils/aura_formatters.dart';
import '../../../core/widgets/aura_chrome.dart';
import '../../../core/widgets/aura_image.dart';
import '../../../data/models/app_user.dart';
import '../../../view_models/aura_app_state.dart';

class AdminAtelierManagementScreen extends StatefulWidget {
  const AdminAtelierManagementScreen({super.key});

  @override
  State<AdminAtelierManagementScreen> createState() =>
      _AdminAtelierManagementScreenState();
}

class _AdminAtelierManagementScreenState
    extends State<AdminAtelierManagementScreen> {
  int _segment = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuraAppState>();
    final requests = state.allCustomRequests;
    final tailors = state.tailors;
    final users = state.allUsers;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AuraSpacing.pageMargin,
        AuraSpacing.lg,
        AuraSpacing.pageMargin,
        110,
      ),
      children: [
        const AuraEditorialHeading(
          eyebrow: 'BESPOKE & STAFF CONTROL',
          title: 'Atelier',
          italicAccent: 'Operations',
        ),
        const SizedBox(height: AuraSpacing.md),

        SegmentedButton<int>(
          segments: [
            ButtonSegment(
              value: 0,
              icon: const Icon(Icons.design_services_outlined),
              label: Text('Stitching (${requests.length})'),
            ),
            ButtonSegment(
              value: 1,
              icon: const Icon(Icons.people_outline),
              label: Text('Users & Tailors (${users.length})'),
            ),
          ],
          selected: {_segment},
          onSelectionChanged: (s) => setState(() => _segment = s.first),
        ),
        const SizedBox(height: AuraSpacing.lg),

        if (_segment == 0) ...[
          if (requests.isEmpty)
            const AuraEmptyState(
              icon: Icons.design_services_outlined,
              title: 'No Stitching Requests',
              subtitle: 'Custom stitching requests from customers appear here.',
            )
          else
            ...requests.map((r) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AuraColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(AuraRadii.xl),
                  boxShadow: AuraShadows.silkCardDepth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${r.requestCode} • Due ${AuraFormatters.shortDate(r.dueDate)}',
                          style: AuraTheme.monoMd(
                            color: AuraColors.primary,
                            size: 12,
                          ),
                        ),
                        const Spacer(),
                        AuraStatusBadge.fromStatus(r.stage.label),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (r.referenceImageUrl.isNotEmpty) ...[
                          SizedBox(
                            width: 58,
                            height: 74,
                            child: AuraImage(
                              imageUrl: r.referenceImageUrl,
                              borderRadius: BorderRadius.circular(AuraRadii.sm),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${r.customerName} — ${r.outfitType}',
                                style: AuraTheme.titleMd(),
                              ),
                              Text(
                                '${r.fabric} • ${r.neckline} • ${r.embroidery}',
                                style: AuraTheme.bodyMd(),
                              ),
                              Text(
                                'Bust ${r.measurements.bust}" • Waist ${r.measurements.waist}" • Hips ${r.measurements.hips}"',
                                style: AuraTheme.monoMd(
                                  color: AuraColors.mutedTaupe,
                                  size: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (r.instructions.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Note: ${r.instructions}',
                        style: AuraTheme.bodyMd(),
                      ),
                    ],
                    if (r.tailorNotes.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AuraColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(AuraRadii.sm),
                        ),
                        child: Text(
                          'Tailor Note: ${r.tailorNotes}',
                          style: AuraTheme.bodyMd(),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String?>(
                      initialValue:
                          tailors.any((t) => t.uid == r.assignedTailorId)
                              ? r.assignedTailorId
                              : null,
                      decoration:
                          const InputDecoration(labelText: 'ASSIGN TAILOR'),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Unassigned'),
                        ),
                        ...tailors.map(
                          (t) => DropdownMenuItem<String?>(
                            value: t.uid,
                            child: Text(t.name),
                          ),
                        ),
                      ],
                      onChanged: (tailorId) {
                        if (tailorId != null) {
                          final t = tailors.firstWhere((e) => e.uid == tailorId);
                          state.assignTailorToCustomRequest(
                            requestId: r.id,
                            tailorId: t.uid,
                            tailorName: t.name,
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${r.requestCode} assigned to ${t.name}',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              );
            }),
        ] else ...[
          ...users.map((u) {
            final isProtectedAdmin = u.role == UserRole.admin;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AuraColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AuraRadii.xl),
                boxShadow: AuraShadows.silkCardDepth,
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AuraColors.champagneBeige,
                    child: Text(
                      u.name.isNotEmpty ? u.name[0].toUpperCase() : 'U',
                      style: AuraTheme.titleMd(color: AuraColors.primary),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(u.name, style: AuraTheme.titleMd()),
                        Text(u.email, style: AuraTheme.bodyMd()),
                        if (u.phone.isNotEmpty)
                          Text(u.phone, style: AuraTheme.monoMd(size: 11)),
                      ],
                    ),
                  ),
                  if (isProtectedAdmin)
                    const AuraStatusBadge(
                      label: 'Admin',
                      tone: AuraBadgeTone.primary,
                    )
                  else
                    DropdownButton<UserRole>(
                      value: u.role,
                      items: const [
                        DropdownMenuItem(
                          value: UserRole.customer,
                          child: Text('Customer'),
                        ),
                        DropdownMenuItem(
                          value: UserRole.tailor,
                          child: Text('Tailor'),
                        ),
                      ],
                      onChanged: (next) {
                        if (next != null) {
                          state.updateUserRole(u.uid, next);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${u.name} role updated to ${next.label}',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }
}
