import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kirana_store/core/money/money_utils.dart';
import 'package:kirana_store/features/billing/domain/cart_item.dart';

void main() {
  final sugar = CartItem(
    id: 'sugar',
    nameSnapshotEn: 'Sugar',
    unit: 'kg',
    rate: Decimal.parse('44'),
    qty: Decimal.one,
    gstRate: Decimal.zero,
    isLoose: true,
  );

  test('"₹50 की चीनी" is billed at exactly ₹50', () {
    final qty = MoneyUtils.calculateReverseQuantity(targetRupeeAmount: Decimal.parse('50'), pricePerUnit: sugar.rate);
    final line = sugar.copyWith(qty: qty, fixedAmount: Decimal.parse('50'));
    expect(line.qty.toString(), '1.136');
    expect(line.lineTotal, Decimal.parse('50'));
  });

  test('changing the weight afterwards goes back to weight × rate', () {
    final byRupee = sugar.copyWith(qty: Decimal.parse('1.136'), fixedAmount: Decimal.parse('50'));
    final byWeight = byRupee.copyWith(qty: Decimal.parse('2'));
    expect(byWeight.fixedAmount, isNull);
    expect(byWeight.lineTotal, Decimal.parse('88'));
  });

  test('bill total uses the exact ₹50 (no round-off needed)', () {
    final result = MoneyUtils.calculateInvoice(
      isGstInvoice: false,
      items: [
        LineItemInput(rate: Decimal.parse('14'), qty: Decimal.one, gstRate: Decimal.zero),
        LineItemInput(
          rate: Decimal.parse('44'),
          qty: Decimal.parse('1.136'),
          gstRate: Decimal.zero,
          fixedTotal: Decimal.parse('50'),
        ),
      ],
    );
    expect(result.subtotal, Decimal.parse('64'));
    expect(result.roundOff, Decimal.zero);
    expect(result.total, Decimal.parse('64'));
  });
}
