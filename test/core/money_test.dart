import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/money/money.dart';

void main() {
  group('Money fixed-point arithmetic', () {
    test('avoids IEEE-754 floating-point drift on decimal additions', () {
      final a = Money.parse('0.10');
      final b = Money.parse('0.20');
      final sum = a + b;

      expect(sum, Money.parse('0.30'));
      expect(sum.paise, 30);
      expect(sum.formatInr(), '₹0.30');
    });

    test('computes multi-batch average cost and partial sell accurately', () {
      // Buy 1 @ ₹100.00 + 2 @ ₹101.00 = ₹302.00 invested for 3 shares
      final lot1 = Money.parse('100.00') * 1;
      final lot2 = Money.parse('101.00') * 2;
      final totalInvested = lot1 + lot2;

      expect(totalInvested, Money.parse('302.00'));
      expect(totalInvested.divideHalfUp(3), Money.parse('100.67'));

      // Partial sell of 1 share keeps proportional exact paise cost basis
      final costRemoved = totalInvested.scaleHalfUp(1, 3);
      expect(costRemoved, Money.parse('100.67'));
      expect(totalInvested - costRemoved, Money.parse('201.33'));
    });

    test('formats Indian grouping and prevents negative zero', () {
      expect(Money.fromRupees(100000).formatInr(), '₹1,00,000.00');
      expect(
        Money.parse('1234567.89').formatInr(signed: true),
        '+₹12,34,567.89',
      );
      expect(Money.parse('-320.5').formatInr(signed: true), '-₹320.50');
      expect(Money.tryParse('-0.00')!.formatInr(signed: true), '₹0.00');
      expect(
        Money.formatPercent(
          const Money.fromPaise(-1),
          Money.fromRupees(1000000),
        ),
        '0.00%',
      );
    });

    test('computes percentage changes accurately', () {
      expect(
        Money.formatPercent(Money.parse('12.45'), Money.parse('1000.00')),
        '+1.25%',
      );
      expect(
        Money.formatPercent(Money.parse('-25.00'), Money.parse('500.00')),
        '-5.00%',
      );
      expect(Money.formatPercent(Money.parse('10.00'), Money.zero), '0.00%');
    });

    test('rejects invalid inputs and guards integer overflow', () {
      expect(Money.tryParse(''), isNull);
      expect(Money.tryParse('abc'), isNull);
      expect(Money.tryParse('12.345'), isNull);
      expect(Money.parse('1285.5').paise, 128550);

      final huge = Money.fromRupees(1000000000000).tryMultiplyByQty(10000000);
      expect(huge, isNull);
    });
  });
}
