import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kirana_store/features/billing/domain/cart_item.dart';
import 'package:kirana_store/features/billing/presentation/widgets/keypad_dialog.dart';

CartItem _sugar() => CartItem(
      id: 'line1',
      productId: 'sugar',
      nameSnapshotEn: 'Sugar (Loose Chini)',
      nameSnapshotHi: 'चीनी (खुली)',
      unit: 'kg',
      rate: Decimal.parse('44'),
      qty: Decimal.one,
      gstRate: Decimal.zero,
      isLoose: true,
    );

Future<void> _open(WidgetTester tester, {required void Function(Decimal) onQty, required void Function(Decimal) onRupees}) {
  tester.view.physicalSize = const Size(400 * 3, 860 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: KeypadDialog(item: _sugar(), hindi: true, onQuantityConfirmed: onQty, onRupeeAmountConfirmed: onRupees),
    ),
  ));
}

Future<void> _keys(WidgetTester tester, String keys) async {
  for (final k in keys.split('')) {
    await tester.tap(find.text(k).last);
    await tester.pump();
  }
}

void main() {
  testWidgets('"₹50 की चीनी": typing 50 in rupee mode gives ₹50, not ₹4450', (tester) async {
    Decimal? rupees;
    await _open(tester, onQty: (_) {}, onRupees: (v) => rupees = v);

    expect(find.text('चीनी (खुली)'), findsOneWidget); // Hindi name in the header
    await tester.tap(find.text('रुपये से (₹)'));
    await tester.pump();
    await _keys(tester, '50');
    await tester.tap(find.text('ठीक है'));
    await tester.pump();

    expect(rupees, Decimal.parse('50'));
  });

  testWidgets('typing a weight replaces the starting 1 kg', (tester) async {
    Decimal? qty;
    await _open(tester, onQty: (v) => qty = v, onRupees: (_) {});

    await _keys(tester, '2.5');
    await tester.tap(find.text('ठीक है'));
    await tester.pump();

    expect(qty, Decimal.parse('2.5'));
  });
}
