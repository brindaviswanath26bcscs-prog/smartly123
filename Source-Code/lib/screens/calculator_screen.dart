import 'package:material_ui/material_ui.dart';

import '../widgets/responsive_center.dart';

enum _RoofMaterial {
  metal('Metal', 0.90),
  tile('Tile', 0.80),
  concrete('Concrete', 0.70);

  const _RoofMaterial(this.label, this.coefficient);

  final String label;
  final double coefficient;
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  double _roofArea = 120;
  double _annualRainfall = 850;
  _RoofMaterial _material = _RoofMaterial.metal;

  double get _annualHarvestLiters => _roofArea * _annualRainfall * _material.coefficient;
  double get _recommendedTankLiters => _annualHarvestLiters * 0.15;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    final resultCard = Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.primary, colors.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.2),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ESTIMATED ANNUAL HARVEST',
            style: textTheme.labelSmall?.copyWith(
              color: Colors.white70,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${_annualHarvestLiters.round()} L / year',
            style: textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.water_rounded, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Recommended tank: ${_recommendedTankLiters.round()} L',
                    style: textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final controlsCard = Card(
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SliderHeader(
              label: 'Roof Area',
              value: '${_roofArea.round()} m²',
              textTheme: textTheme,
              colors: colors,
            ),
            Slider(
              value: _roofArea,
              min: 20,
              max: 500,
              divisions: 48,
              onChanged: (v) => setState(() => _roofArea = v),
            ),
            const SizedBox(height: 12),
            _SliderHeader(
              label: 'Annual Rainfall',
              value: '${_annualRainfall.round()} mm',
              textTheme: textTheme,
              colors: colors,
            ),
            Slider(
              value: _annualRainfall,
              min: 200,
              max: 2500,
              divisions: 46,
              onChanged: (v) => setState(() => _annualRainfall = v),
            ),
            const SizedBox(height: 16),
            Text(
              'Roof Material',
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final item in _RoofMaterial.values)
                  ChoiceChip(
                    label: Text('${item.label} (${(item.coefficient * 100).round()}%)'),
                    selected: _material == item,
                    onSelected: (_) => setState(() => _material = item),
                  ),
              ],
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Rainwater calculator')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: ResponsiveCenter(
          child: isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: controlsCard),
                    const SizedBox(width: 20),
                    Expanded(flex: 4, child: resultCard),
                  ],
                )
              : Column(
                  children: [
                    resultCard,
                    const SizedBox(height: 16),
                    controlsCard,
                  ],
                ),
        ),
      ),
    );
  }
}

class _SliderHeader extends StatelessWidget {
  const _SliderHeader({
    required this.label,
    required this.value,
    required this.textTheme,
    required this.colors,
  });

  final String label;
  final String value;
  final TextTheme textTheme;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
        const Spacer(),
        Text(
          value,
          style: textTheme.titleSmall?.copyWith(
            color: colors.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
