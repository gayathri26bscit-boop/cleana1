import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import 'widgets/waste_bin_illustration.dart';

class _SegregationGuide {
  const _SegregationGuide({
    required this.title,
    required this.binLabel,
    required this.color,
    required this.emblem,
    required this.summary,
    required this.acceptedItems,
    required this.avoidItems,
  });

  final String title;
  final String binLabel;
  final Color color;
  final IconData emblem;
  final String summary;
  final List<String> acceptedItems;
  final List<String> avoidItems;
}

/// Educational recycling awareness page featuring custom bin illustrations and segregation rules.
class RecyclingAwarenessScreen extends StatelessWidget {
  const RecyclingAwarenessScreen({super.key});

  static const _guides = [
    _SegregationGuide(
      title: 'Wet / Organic Waste',
      binLabel: 'Green Bin',
      color: AppColors.emerald,
      emblem: Icons.eco_rounded,
      summary:
          'Biodegradable kitchen and garden waste that can be composted into nutrient-rich soil.',
      acceptedItems: [
        'Fruit & vegetable peels',
        'Food scraps',
        'Coffee grounds',
        'Dry leaves & flowers',
      ],
      avoidItems: ['Plastic bags', 'Foil wrappers'],
    ),
    _SegregationGuide(
      title: 'Dry Recyclables',
      binLabel: 'Blue Bin',
      color: Color(0xFF0284C7),
      emblem: Icons.recycling_rounded,
      summary:
          'Clean, dry paper, plastic, metal, and glass items sent to recycling centers.',
      acceptedItems: [
        'PET plastic bottles',
        'Cardboard & paper',
        'Aluminum cans',
        'Clean glass jars',
      ],
      avoidItems: ['Soiled food boxes', 'Wet tissues'],
    ),
    _SegregationGuide(
      title: 'E-Waste & Batteries',
      binLabel: 'Amber Bin',
      color: Color(0xFFD97706),
      emblem: Icons.bolt_rounded,
      summary:
          'Discarded electronics and cells containing metals that need specialized recycling.',
      acceptedItems: [
        'Used batteries',
        'Broken chargers',
        'Old cables & earpieces',
        'Compact bulbs',
      ],
      avoidItems: ['Regular household trash'],
    ),
    _SegregationGuide(
      title: 'Hazardous / Reject',
      binLabel: 'Red Bin',
      color: Color(0xFFDC2626),
      emblem: Icons.warning_amber_rounded,
      summary:
          'Sanitary, medical, or sharp waste wrapped safely to protect cleanup workers.',
      acceptedItems: [
        'Sanitary items',
        'Broken glass (wrapped)',
        'Expired medicines',
        'Paint cans',
      ],
      avoidItems: ['Mixing with recyclables'],
    ),
  ];

  static const _tips = [
    (
      icon: Icons.water_drop_outlined,
      title: 'Rinse & Dry',
      body: 'Give plastic bottles and cans a quick rinse so they stay recyclable.',
    ),
    (
      icon: Icons.inventory_2_outlined,
      title: 'Flatten Cardboard',
      body: 'Break down cartons to save pickup space during neighborhood drives.',
    ),
    (
      icon: Icons.compost_rounded,
      title: 'Compost Organics',
      body: 'Keep fruit peels and leaves separate to turn waste into garden compost.',
    ),
    (
      icon: Icons.health_and_safety_outlined,
      title: 'Wrap Sharps Safely',
      body: 'Wrap broken glass in newspaper and label it clearly before handing over.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recycling Awareness',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            Text(
              'Waste segregation guide & tips',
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
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
            children: [
              // Hero Banner
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Reduce · Reuse · Recycle',
                            style: TextStyle(
                              color: AppColors.softMint,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Sort Right for a Cleaner City',
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              height: 1.15,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Proper segregation keeps plastics out of landfills and helps cleanup squads recycle faster.',
                            style: TextStyle(
                              color: AppColors.mintTint,
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.recycling_rounded,
                        color: AppColors.white,
                        size: 40,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // 3R quick pills
              const Row(
                children: [
                  Expanded(
                    child: _ThreeRPill(
                      icon: Icons.minimize_rounded,
                      label: 'Reduce',
                      detail: 'Less single-use',
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: _ThreeRPill(
                      icon: Icons.autorenew_rounded,
                      label: 'Reuse',
                      detail: 'Bags & bottles',
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: _ThreeRPill(
                      icon: Icons.recycling_rounded,
                      label: 'Recycle',
                      detail: 'Sort by bin',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Waste Segregation Bins',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              ..._guides.map(
                (guide) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              WasteBinIllustration(
                                binColor: guide.color,
                                emblemIcon: guide.emblem,
                                size: 74,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            guide.color.withValues(alpha: 0.14),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        guide.binLabel,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: guide.color,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      guide.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      guide.summary,
                                      style: TextStyle(
                                        fontSize: 12,
                                        height: 1.35,
                                        color: secondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Row(
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                size: 15,
                                color: AppColors.primary,
                              ),
                              SizedBox(width: 5),
                              Text(
                                'Accepted (Do)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: guide.acceptedItems
                                .map(
                                  (item) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppColors.darkSurface
                                          : AppColors.mintSurface,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: isDark
                                            ? AppColors.darkBorder
                                            : AppColors.borderLight,
                                      ),
                                    ),
                                    child: Text(
                                      item,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.cancel_rounded,
                                size: 15,
                                color: AppColors.error,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  "Avoid (Don't): ${guide.avoidItems.join(', ')}",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: secondary,
                                    fontWeight: FontWeight.w600,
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
              const SizedBox(height: 8),
              Text(
                'Quick Sorting Tips',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              ..._tips.map(
                (tip) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.mintTint,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(tip.icon, color: AppColors.primary),
                      ),
                      title: Text(
                        tip.title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      subtitle: Text(
                        tip.body,
                        style: TextStyle(fontSize: 12, color: secondary),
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
  }
}

class _ThreeRPill extends StatelessWidget {
  const _ThreeRPill({
    required this.icon,
    required this.label,
    required this.detail,
  });

  final IconData icon;
  final String label;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color:
                    isDark ? AppColors.darkTextPrimary : AppColors.primaryDark,
              ),
            ),
            Text(
              detail,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
