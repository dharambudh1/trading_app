import 'package:material_ui/material_ui.dart';

import '../../domain/market/stock_info.dart';

/// Sector-tinted squircle monogram avatar for crisp visual stock scanning.
class StockAvatar extends StatelessWidget {
  const StockAvatar({
    super.key,
    required this.stock,
    this.size = 40,
  });

  final StockInfo stock;
  final double size;

  Color _sectorColor(StockSector sector) => switch (sector) {
        StockSector.energyRetail => const Color(0xFFF59E0B),
        StockSector.itServices => const Color(0xFF3B82F6),
        StockSector.banking => const Color(0xFF10B981),
        StockSector.fmcg => const Color(0xFF8B5CF6),
        StockSector.infrastructure => const Color(0xFF06B6D4),
        StockSector.telecom => const Color(0xFFEC4899),
      };

  @override
  Widget build(BuildContext context) {
    final base = _sectorColor(stock.sector);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            base.withValues(alpha: 0.24),
            base.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
        border: Border.all(color: base.withValues(alpha: 0.42)),
      ),
      child: Text(
        stock.monogram,
        style: TextStyle(
          fontSize: size * 0.34,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
          color: base,
        ),
      ),
    );
  }
}
