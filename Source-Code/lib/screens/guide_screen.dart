import 'package:material_ui/material_ui.dart';

import '../widgets/responsive_center.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  static const _guides = [
    (
      icon: Icons.roofing_rounded,
      title: 'Roof & Gutters',
      summary: 'Keep gutters clear of leaves and debris before rainy months to maximize clean runoff.',
    ),
    (
      icon: Icons.filter_alt_rounded,
      title: 'First-Flush Diverter',
      summary: 'Divert the first 1–2 mm of rainfall to wash away dust before water enters your tank.',
    ),
    (
      icon: Icons.water_damage_rounded,
      title: 'Smart Tank Sizing',
      summary: 'Size storage to 15–20% of annual roof runoff for a practical balance of cost and supply.',
    ),
    (
      icon: Icons.auto_awesome_rounded,
      title: 'Smartly Writing Tools',
      summary: 'Use Quick Note modes to polish, simplify, summarize, or expand notes in one tap.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 840 ? 2 : 1;

    return Scaffold(
      appBar: AppBar(title: const Text('Water guide')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: ResponsiveCenter(
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _guides.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              mainAxisExtent: 152,
            ),
            itemBuilder: (context, index) {
              final item = _guides[index];
              return Card(
                color: colors.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(item.icon, color: colors.onPrimaryContainer, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              item.title,
                              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              item.summary,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                                height: 1.4,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
