import 'package:flutter/material.dart';

import '../core/l10n/app_strings.dart';
import '../core/utils/formatters.dart';
import 'minimal_card.dart';

class StudySplitCard extends StatelessWidget {
  const StudySplitCard({
    super.key,
    required this.academicAmount,
    required this.pocketAmount,
    required this.currencySymbol,
    required this.strings,
  });

  final double academicAmount;
  final double pocketAmount;
  final String currencySymbol;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final total = academicAmount + pocketAmount;
    final academicRatio = total > 0 ? academicAmount / total : 0.5;
    final academicPct = total > 0 ? (academicRatio * 100).round() : 0;
    final pocketPct = total > 0 ? 100 - academicPct : 0;

    final pocketColor = scheme.onSurface.withAlpha(105);

    return MinimalCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.studySplitTitle,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  Expanded(
                    flex: (academicRatio * 1000).round().clamp(1, 999),
                    child: Container(color: scheme.primary),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    flex: ((1 - academicRatio) * 1000).round().clamp(1, 999),
                    child: Container(color: pocketColor),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _SplitLegend(
                  color: scheme.primary,
                  label: '${strings.academicExpenses} ($academicPct%)',
                  value: AppFormatters.formatCurrency(
                    academicAmount,
                    symbol: currencySymbol,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SplitLegend(
                  color: pocketColor,
                  label: '${strings.pocketExpenses} ($pocketPct%)',
                  value: AppFormatters.formatCurrency(
                    pocketAmount,
                    symbol: currencySymbol,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SplitLegend extends StatelessWidget {
  const _SplitLegend({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  color: scheme.onSurface.withAlpha(165),
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
