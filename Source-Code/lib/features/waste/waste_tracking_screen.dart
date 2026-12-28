import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/waste_entry.dart';
import '../../services/campaign_service.dart';
import '../../services/waste_service.dart';

/// Dashboard tracking collected waste quantities by type and per-campaign progress.
class WasteTrackingScreen extends StatelessWidget {
  const WasteTrackingScreen({
    super.key,
    required this.wasteService,
    required this.campaignService,
    this.onOpenGallery,
    this.onOpenRecyclingGuide,
  });

  final WasteService wasteService;
  final CampaignService campaignService;
  final VoidCallback? onOpenGallery;
  final VoidCallback? onOpenRecyclingGuide;

  Future<void> _openLogSheet(BuildContext context) {
    final campaigns = campaignService.allCampaigns;
    final formKey = GlobalKey<FormState>();
    final weightController = TextEditingController(text: '25');
    final notesController = TextEditingController();
    var selectedType = WasteType.plastic;
    var selectedCampaignId =
        campaigns.isNotEmpty ? campaigns.first.id : '';

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final isDark = Theme.of(sheetContext).brightness == Brightness.dark;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;
            return Container(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.white,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.borderStrong,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Log Collected Waste',
                            style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (campaigns.isNotEmpty)
                        DropdownButtonFormField<String>(
                          initialValue: selectedCampaignId,
                          isExpanded: true,
                          decoration:
                              const InputDecoration(labelText: 'Campaign'),
                          items: campaigns
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c.id,
                                  child: Text(
                                    c.title,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setSheetState(() => selectedCampaignId = value);
                            }
                          },
                        ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<WasteType>(
                              initialValue: selectedType,
                              decoration: const InputDecoration(
                                labelText: 'Waste type',
                              ),
                              items: WasteType.values
                                  .map(
                                    (t) => DropdownMenuItem(
                                      value: t,
                                      child: Text(t.label),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setSheetState(() => selectedType = value);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: weightController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              validator: (value) {
                                final parsed =
                                    double.tryParse(value?.trim() ?? '');
                                if (parsed == null || parsed <= 0) {
                                  return 'Enter valid kg';
                                }
                                return null;
                              },
                              decoration: const InputDecoration(
                                labelText: 'Weight (kg)',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: notesController,
                        decoration: const InputDecoration(
                          labelText: 'Notes (optional)',
                          hintText: 'e.g., Sorted plastics at Zone 4',
                        ),
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final kg =
                              double.parse(weightController.text.trim());
                          await wasteService.logWaste(
                            campaignId: selectedCampaignId,
                            type: selectedType,
                            weightKg: kg,
                            notes: notesController.text,
                          );
                          if (!ctx.mounted) return;
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Logged ${kg.toStringAsFixed(0)} kg of ${selectedType.label} waste',
                                ),
                              ),
                            );
                        },
                        icon: const Icon(Icons.recycling_rounded),
                        label: const Text('Save Waste Log'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      weightController.dispose();
      notesController.dispose();
    });
  }

  Color _colorForType(WasteType type) => switch (type) {
        WasteType.plastic => AppColors.primary,
        WasteType.organic => AppColors.emerald,
        WasteType.paper => AppColors.tealAccent,
        WasteType.metal => const Color(0xFF0E7490),
        WasteType.mixed => AppColors.warningFg,
      };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([wasteService, campaignService]),
      builder: (context, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final secondary =
            isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
        final totalKg = wasteService.totalCollectedKg;
        final goalPct = (wasteService.monthlyGoalProgress * 100).round();
        final typeTotals = wasteService.totalsByType;
        final campaigns = campaignService.allCampaigns;
        final entries = wasteService.allEntries;

        return Scaffold(
          appBar: AppBar(
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Waste Tracking',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                Text(
                  'Collected waste & campaign progress',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(
                height: 1,
                color: isDark ? AppColors.darkBorder : AppColors.borderLight,
              ),
            ),
            actions: [
              if (onOpenRecyclingGuide != null)
                IconButton(
                  tooltip: 'Recycling Guide',
                  onPressed: onOpenRecyclingGuide,
                  icon: const Icon(Icons.menu_book_rounded),
                ),
              if (onOpenGallery != null)
                IconButton(
                  tooltip: 'Before & After Gallery',
                  onPressed: onOpenGallery,
                  icon: const Icon(Icons.compare_rounded),
                ),
              TextButton.icon(
                onPressed: () => _openLogSheet(context),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text(
                  'Log',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
                children: [
                  // Hero Collected Waste Card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: AppColors.heroGradient,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                'Total Collected Waste',
                                style: TextStyle(
                                  color: AppColors.mintSurface,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '$goalPct% of goal',
                              style: const TextStyle(
                                color: AppColors.mintTint,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${totalKg.toStringAsFixed(0)} kg',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: wasteService.monthlyGoalProgress,
                            minHeight: 8,
                            backgroundColor:
                                AppColors.white.withValues(alpha: 0.2),
                            valueColor: const AlwaysStoppedAnimation(
                              AppColors.softMint,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Expanded(
                              child: _HeroStat(
                                value: '${AppConstants.monthlyWasteGoalKg} kg',
                                label: 'Target',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _HeroStat(
                                value: '${entries.length}',
                                label: 'Logs',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _HeroStat(
                                value:
                                    '${wasteService.averagePerEntryKg.toStringAsFixed(0)} kg',
                                label: 'Avg/Log',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Breakdown by waste type
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Waste Breakdown by Type',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 12),
                          ...WasteType.values.map((type) {
                            final kg = typeTotals[type] ?? 0;
                            final ratio =
                                totalKg > 0 ? (kg / totalKg).clamp(0.0, 1.0) : 0.0;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        type.label,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        '${kg.toStringAsFixed(0)} kg (${(ratio * 100).round()}%)',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: secondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: LinearProgressIndicator(
                                      value: ratio,
                                      minHeight: 7,
                                      backgroundColor: isDark
                                          ? AppColors.darkSurface
                                          : AppColors.fieldFill,
                                      valueColor: AlwaysStoppedAnimation(
                                        _colorForType(type),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Campaign waste progress
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Campaign Progress',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 12),
                          ...campaigns.map((campaign) {
                            final collected =
                                wasteService.collectedForCampaign(campaign.id);
                            final target =
                                wasteService.targetForCampaign(campaign.id);
                            final progress = target > 0
                                ? (collected / target).clamp(0.0, 1.0)
                                : 0.0;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          campaign.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '${collected.toStringAsFixed(0)}/${target.toStringAsFixed(0)} kg',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: LinearProgressIndicator(
                                      value: progress,
                                      minHeight: 8,
                                      backgroundColor: isDark
                                          ? AppColors.darkSurface
                                          : AppColors.fieldFill,
                                      valueColor: const AlwaysStoppedAnimation(
                                        AppColors.emerald,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  // Recent Waste Logs
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Collection Logs (${entries.length})',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      TextButton.icon(
                        onPressed: () => _openLogSheet(context),
                        icon: const Icon(Icons.add_rounded, size: 16),
                        label: const Text('Add Log'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...entries.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: ListTile(
                          leading: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppColors.mintTint,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.recycling_rounded,
                              color: _colorForType(entry.type),
                            ),
                          ),
                          title: Text(
                            campaignService
                                .campaignTitleById(entry.campaignId),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            entry.notes.isNotEmpty
                                ? '${entry.type.label} · ${entry.notes}'
                                : entry.type.label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, color: secondary),
                          ),
                          trailing: Text(
                            '${entry.weightKg.toStringAsFixed(0)} kg',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: AppColors.mintTint, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
