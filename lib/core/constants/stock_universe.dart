import '../../domain/market/stock_info.dart';
import '../money/money.dart';

/// The fixed universe of 10 NSE stocks used consistently across the app.
abstract final class StockUniverse {
  static final List<StockInfo> all = List.unmodifiable([
    const StockInfo(
      symbol: 'RELIANCE',
      companyName: 'Reliance Industries Ltd',
      sector: StockSector.energyRetail,
      startingPrice: Money.fromPaise(128550), // ₹1,285.50
    ),
    const StockInfo(
      symbol: 'TCS',
      companyName: 'Tata Consultancy Services',
      sector: StockSector.itServices,
      startingPrice: Money.fromPaise(412075), // ₹4,120.75
    ),
    const StockInfo(
      symbol: 'INFY',
      companyName: 'Infosys Ltd',
      sector: StockSector.itServices,
      startingPrice: Money.fromPaise(189040), // ₹1,890.40
    ),
    const StockInfo(
      symbol: 'HDFCBANK',
      companyName: 'HDFC Bank Ltd',
      sector: StockSector.banking,
      startingPrice: Money.fromPaise(174525), // ₹1,745.25
    ),
    const StockInfo(
      symbol: 'ICICIBANK',
      companyName: 'ICICI Bank Ltd',
      sector: StockSector.banking,
      startingPrice: Money.fromPaise(131260), // ₹1,312.60
    ),
    const StockInfo(
      symbol: 'SBIN',
      companyName: 'State Bank of India',
      sector: StockSector.banking,
      startingPrice: Money.fromPaise(83580), // ₹835.80
    ),
    const StockInfo(
      symbol: 'ITC',
      companyName: 'ITC Ltd',
      sector: StockSector.fmcg,
      startingPrice: Money.fromPaise(47835), // ₹478.35
    ),
    const StockInfo(
      symbol: 'LT',
      companyName: 'Larsen & Toubro Ltd',
      sector: StockSector.infrastructure,
      startingPrice: Money.fromPaise(364090), // ₹3,640.90
    ),
    const StockInfo(
      symbol: 'BHARTIARTL',
      companyName: 'Bharti Airtel Ltd',
      sector: StockSector.telecom,
      startingPrice: Money.fromPaise(162515), // ₹1,625.15
    ),
    const StockInfo(
      symbol: 'AXISBANK',
      companyName: 'Axis Bank Ltd',
      sector: StockSector.banking,
      startingPrice: Money.fromPaise(116845), // ₹1,168.45
    ),
  ]);

  static final Map<String, StockInfo> bySymbol = Map.unmodifiable({
    for (final stock in all) stock.symbol: stock,
  });

  static final List<String> symbols = List.unmodifiable([
    for (final stock in all) stock.symbol,
  ]);

  // Checks whether the given stock symbol belongs to the app universe.
  static bool contains(String symbol) => bySymbol.containsKey(symbol);

  // Returns the matching stock metadata or throws if the symbol is unknown.
  static StockInfo require(String symbol) {
    final stock = bySymbol[symbol];
    if (stock == null) {
      throw ArgumentError.value(symbol, 'symbol', 'Unknown stock symbol');
    }
    return stock;
  }
}
