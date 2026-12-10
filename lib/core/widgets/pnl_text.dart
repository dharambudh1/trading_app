import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../money/money.dart';

/// Displays signed P&L in ₹ and % with consistent gain/loss color & tabular digits.
class PnlText extends StatelessWidget {
  const PnlText({
    super.key,
    required this.pnl,
    required this.investedBasis,
    this.fontSize = 13.5,
    this.fontWeight = FontWeight.w700,
    this.showPercent = true,
  });

  final Money pnl;
  final Money investedBasis;
  final double fontSize;
  final FontWeight fontWeight;
  final bool showPercent;

  // Builds formatted gain/loss text in INR and optional percentage.
  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = palette.pnlColor(pnl.paise);
    final amount = pnl.formatInr(signed: true);
    final pct = showPercent
        ? ' (${Money.formatPercent(pnl, investedBasis)})'
        : '';

    return Text(
      '$amount$pct',
      style: AppTheme.numericStyle(
        context,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
      ),
    );
  }
}
