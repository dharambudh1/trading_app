import 'package:equatable/equatable.dart';

/// Exact fixed-point monetary representation in paise (1 INR = 100 paise).
///
/// Uses 64-bit integer arithmetic and [BigInt] overflow guards so currency math
/// never suffers from IEEE-754 floating-point drift.
class Money extends Equatable implements Comparable<Money> {
  const Money.fromPaise(this.paise);

  factory Money.fromRupees(int rupees) => Money.fromPaise(rupees * 100);

  /// Exact integer paise (100 paise = ₹1.00).
  final int paise;

  static const Money zero = Money.fromPaise(0);

  static final RegExp _decimalPattern = RegExp(r'^([+-])?(\d+)(?:\.(\d*))?$');
  static final BigInt _maxSafeInt64 = BigInt.from(9223372036854775807);
  static final BigInt _minSafeInt64 = BigInt.from(-9223372036854775808);

  /// Parses a decimal rupee string (e.g. `"1285.5"`, `"-42.05"`, `"100"`) into
  /// exact [Money] without going through floating-point [double].
  ///
  /// Returns `null` if [raw] is malformed, empty, or has more than 2 decimal places.
  static Money? tryParse(String raw) {
    final trimmed = raw.trim().replaceAll(',', '');
    if (trimmed.isEmpty) return null;

    final match = _decimalPattern.firstMatch(trimmed);
    if (match == null) return null;

    final signStr = match.group(1);
    final wholeStr = match.group(2)!;
    final fracStr = match.group(3) ?? '';
    if (fracStr.length > 2) return null;

    final whole = BigInt.tryParse(wholeStr);
    if (whole == null) return null;

    final paddedFrac = fracStr.padRight(2, '0');
    final frac = paddedFrac.isEmpty ? BigInt.zero : BigInt.parse(paddedFrac);

    var totalPaise = whole * BigInt.from(100) + frac;
    if (signStr == '-') {
      totalPaise = -totalPaise;
    }

    if (totalPaise > _maxSafeInt64 || totalPaise < _minSafeInt64) {
      return null;
    }

    final value = totalPaise.toInt();
    return value == 0 ? Money.zero : Money.fromPaise(value);
  }

  /// Parses [raw] or throws [FormatException].
  factory Money.parse(String raw) {
    final parsed = tryParse(raw);
    if (parsed == null) {
      throw FormatException('Invalid Money format: "$raw"');
    }
    return parsed;
  }

  // Returns true when monetary amount equals zero.
  bool get isZero => paise == 0;

  // Returns true when monetary amount is strictly positive.
  bool get isPositive => paise > 0;

  // Returns true when monetary amount is strictly negative.
  bool get isNegative => paise < 0;

  // Returns the non-negative magnitude of this monetary value.
  Money abs() => paise < 0 ? Money.fromPaise(-paise) : this;

  // Negates the monetary amount while preserving canonical zero.
  Money operator -() => paise == 0 ? Money.zero : Money.fromPaise(-paise);

  // Returns the sum of this monetary value and other.
  Money operator +(Money other) => Money.fromPaise(paise + other.paise);

  // Returns the difference between this monetary value and other.
  Money operator -(Money other) => Money.fromPaise(paise - other.paise);

  // Returns true when this monetary value is less than other.
  bool operator <(Money other) => paise < other.paise;

  // Returns true when this monetary value is less than or equal to other.
  bool operator <=(Money other) => paise <= other.paise;

  // Returns true when this monetary value is greater than other.
  bool operator >(Money other) => paise > other.paise;

  // Returns true when this monetary value is greater than or equal to other.
  bool operator >=(Money other) => paise >= other.paise;

  /// Multiplies by an integer [quantity], returning `null` if overflow occurs.
  Money? tryMultiplyByQty(int quantity) {
    final product = BigInt.from(paise) * BigInt.from(quantity);
    if (product > _maxSafeInt64 || product < _minSafeInt64) {
      return null;
    }
    return Money.fromPaise(product.toInt());
  }

  // Multiplies this monetary value by integer share quantity or throws on overflow.
  Money operator *(int quantity) {
    final result = tryMultiplyByQty(quantity);
    if (result == null) {
      throw RangeError('Money multiplication overflow: $paise * $quantity');
    }
    return result;
  }

  /// Divides by positive integer [divisor] using half-up rounding to nearest paisa.
  Money divideHalfUp(int divisor) {
    if (divisor <= 0) {
      throw ArgumentError.value(divisor, 'divisor', 'Must be positive');
    }
    if (paise == 0) return Money.zero;

    final negative = paise < 0;
    final absNumerator = BigInt.from(negative ? -paise : paise);
    final divBig = BigInt.from(divisor);
    final rounded =
        ((absNumerator * BigInt.two) + divBig) ~/ (BigInt.two * divBig);
    final result = negative ? -rounded.toInt() : rounded.toInt();
    return result == 0 ? Money.zero : Money.fromPaise(result);
  }

  /// Proportionally scales [this] by `numerator / denominator` using half-up rounding.
  Money scaleHalfUp(int numerator, int denominator) {
    if (denominator <= 0) {
      throw ArgumentError.value(denominator, 'denominator', 'Must be positive');
    }
    if (paise == 0 || numerator == 0) return Money.zero;

    final raw = BigInt.from(paise) * BigInt.from(numerator);
    final negative = raw.isNegative;
    final absRaw = raw.abs();
    final divBig = BigInt.from(denominator);
    final rounded = ((absRaw * BigInt.two) + divBig) ~/ (BigInt.two * divBig);
    final result = negative ? -rounded.toInt() : rounded.toInt();
    return result == 0 ? Money.zero : Money.fromPaise(result);
  }

  /// Maximum whole shares affordable with [this] balance at [unitPrice].
  int maxWholeUnitsAt(Money unitPrice) {
    if (paise <= 0 || unitPrice.paise <= 0) return 0;
    return paise ~/ unitPrice.paise;
  }

  /// Formats [change] over [basis] as a 2-decimal percentage string using exact
  /// integer/BigInt arithmetic (never produces `-0.00%`).
  static String formatPercent(Money change, Money basis, {bool signed = true}) {
    if (basis.paise <= 0 || change.paise == 0) {
      return '0.00%';
    }
    final negative = change.paise < 0;
    final absChange = BigInt.from(negative ? -change.paise : change.paise);
    final absBasis = BigInt.from(basis.paise);

    // 10000 = 100% * 100 (for 2 decimal digits of percentage)
    final scaled = absChange * BigInt.from(10000);
    final roundedHundredths =
        ((scaled * BigInt.two) + absBasis) ~/ (BigInt.two * absBasis);
    final hundredths = roundedHundredths.toInt();

    if (hundredths == 0) {
      return '0.00%';
    }

    final whole = hundredths ~/ 100;
    final frac = (hundredths % 100).toString().padLeft(2, '0');
    final prefix = negative ? '-' : (signed ? '+' : '');
    return '$prefix$whole.$frac%';
  }

  /// Formats as Indian Rupee currency (e.g. `₹1,00,000.00`, `+₹1,245.50`).
  String formatInr({bool signed = false, bool showSymbol = true}) {
    final symbol = showSymbol ? '₹' : '';
    if (paise == 0) {
      return '${symbol}0.00';
    }

    final negative = paise < 0;
    final absPaise = negative ? -paise : paise;
    final wholeRupees = absPaise ~/ 100;
    final remPaise = (absPaise % 100).toString().padLeft(2, '0');
    final groupedWhole = _formatIndianGrouping(wholeRupees);
    final prefix = negative ? '-' : (signed ? '+' : '');

    return '$prefix$symbol$groupedWhole.$remPaise';
  }

  /// Formats plain decimal string suitable for serialization or text input.
  String toDecimalString() {
    final negative = paise < 0;
    final absPaise = negative ? -paise : paise;
    final whole = absPaise ~/ 100;
    final frac = (absPaise % 100).toString().padLeft(2, '0');
    return '${negative ? '-' : ''}$whole.$frac';
  }

  // Applies Indian digit grouping (e.g. 12,34,567) to whole rupee integer part.
  static String _formatIndianGrouping(int value) {
    final digits = value.toString();
    if (digits.length <= 3) return digits;

    final lastThree = digits.substring(digits.length - 3);
    final remaining = digits.substring(0, digits.length - 3);
    final buffer = StringBuffer();

    for (var i = 0; i < remaining.length; i++) {
      buffer.write(remaining[i]);
      final charsLeft = remaining.length - 1 - i;
      if (charsLeft > 0 && charsLeft % 2 == 0) {
        buffer.write(',');
      }
    }
    buffer
      ..write(',')
      ..write(lastThree);
    return buffer.toString();
  }

  // Compares two Money instances chronologically by paisa value.
  @override
  int compareTo(Money other) => paise.compareTo(other.paise);

  // Returns Equatable properties containing the underlying paisa value.
  @override
  List<Object?> get props => [paise];

  // Formats Money using INR formatting for debugging and logs.
  @override
  String toString() => formatInr();
}
