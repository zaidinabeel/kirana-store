import 'dart:math';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'app_database.dart';

class SeedData {
  static final _initialSeed = Expando<Future<void>>();

  /// Seeds [db] once per database instance; concurrent callers share the same future.
  static Future<void> ensureSeeded(AppDatabase db) => _initialSeed[db] ??= populate(db);

  /// Removes the sample products, customers and bills so a real shop starts empty.
  /// Categories are kept because they are useful for any shop.
  static Future<void> clearSampleData(AppDatabase db) async {
    await db.transaction(() async {
      await db.delete(db.invoiceItems).go();
      await db.delete(db.payments).go();
      await db.delete(db.invoices).go();
      await db.delete(db.stockLedger).go();
      await db.delete(db.purchaseItems).go();
      await db.delete(db.purchases).go();
      await db.delete(db.suppliers).go();
      await db.delete(db.products).go();
      await db.delete(db.customers).go();
      await db.delete(db.expenses).go();
    });
  }

  static Future<void> populate(AppDatabase db) async {
    final existingCount = await db.select(db.categories).get();
    if (existingCount.isNotEmpty) return; // Already seeded

    final now = DateTime.now().millisecondsSinceEpoch;

    // 1. Categories
    final catStaples = const Uuid().v4();
    final catSnacks = const Uuid().v4();
    final catDairy = const Uuid().v4();
    final catPersonalCare = const Uuid().v4();
    final catVegetables = const Uuid().v4();

    await db.into(db.categories).insert(
          CategoriesCompanion.insert(
            id: catStaples,
            nameEn: 'Staples & Grains',
            nameHi: const Value('अनाज और दालें'),
            createdAt: now,
          ),
        );
    await db.into(db.categories).insert(
          CategoriesCompanion.insert(
            id: catSnacks,
            nameEn: 'Biscuits & Snacks',
            nameHi: const Value('बिस्कुट और नमकीन'),
            createdAt: now,
          ),
        );
    await db.into(db.categories).insert(
          CategoriesCompanion.insert(
            id: catDairy,
            nameEn: 'Dairy & Beverages',
            nameHi: const Value('दूध और चाय-कॉफ़ी'),
            createdAt: now,
          ),
        );
    await db.into(db.categories).insert(
          CategoriesCompanion.insert(
            id: catPersonalCare,
            nameEn: 'Soaps & Cleaners',
            nameHi: const Value('साबुन और सर्फ'),
            createdAt: now,
          ),
        );
    await db.into(db.categories).insert(
          CategoriesCompanion.insert(
            id: catVegetables,
            nameEn: 'Fresh Loose Produce',
            nameHi: const Value('सब्जियां और खुला सामान'),
            createdAt: now,
          ),
        );

    // 2. Realistic Indian Kirana Products
    final productsList = [
      // Packed Items with standard barcodes
      ProductsCompanion.insert(
        id: const Uuid().v4(),
        barcode: const Value('8901030000010'),
        nameEn: 'Aashirvaad Shudh Chakki Atta 5kg',
        nameHi: const Value('आशीर्वाद शुध्द चक्की आटा 5 किग्रा'),
        categoryId: Value(catStaples),
        itemType: 'packed',
        unit: 'piece',
        price: 245.0,
        mrp: const Value(260.0),
        gstRate: const Value(0.0),
        hsnCode: const Value('1101'),
        stockQty: const Value(18.0),
        reorderLevel: const Value(5.0),
        createdAt: now,
        updatedAt: now,
      ),
      ProductsCompanion.insert(
        id: const Uuid().v4(),
        barcode: const Value('8901030000027'),
        nameEn: 'Tata Salt Vacuum Evaporated 1kg',
        nameHi: const Value('टाटा नमक 1 किग्रा'),
        categoryId: Value(catStaples),
        itemType: 'packed',
        unit: 'piece',
        price: 28.0,
        mrp: const Value(30.0),
        gstRate: const Value(0.0),
        hsnCode: const Value('2501'),
        stockQty: const Value(45.0),
        reorderLevel: const Value(10.0),
        createdAt: now,
        updatedAt: now,
      ),
      ProductsCompanion.insert(
        id: const Uuid().v4(),
        barcode: const Value('8901030000034'),
        nameEn: 'Fortune Premium Kachi Ghani Mustard Oil 1L',
        nameHi: const Value('फॉर्च्यून कच्ची घानी सरसों का तेल 1 लीटर'),
        categoryId: Value(catStaples),
        itemType: 'packed',
        unit: 'piece',
        price: 155.0,
        mrp: const Value(170.0),
        gstRate: const Value(5.0),
        hsnCode: const Value('1514'),
        stockQty: const Value(24.0),
        reorderLevel: const Value(6.0),
        createdAt: now,
        updatedAt: now,
      ),
      ProductsCompanion.insert(
        id: const Uuid().v4(),
        barcode: const Value('8901030000041'),
        nameEn: 'Maggi 2-Minute Masala Noodles 70g',
        nameHi: const Value('मैगी 2-मिनट मसाला नूडल्स 70 ग्राम'),
        categoryId: Value(catSnacks),
        itemType: 'packed',
        unit: 'piece',
        price: 14.0,
        mrp: const Value(14.0),
        gstRate: const Value(12.0),
        hsnCode: const Value('1902'),
        stockQty: const Value(60.0),
        reorderLevel: const Value(12.0),
        createdAt: now,
        updatedAt: now,
      ),
      ProductsCompanion.insert(
        id: const Uuid().v4(),
        barcode: const Value('8901030000058'),
        nameEn: 'Parle-G Gold Biscuits 100g',
        nameHi: const Value('पारले-जी गोल्ड बिस्कुट 100 ग्राम'),
        categoryId: Value(catSnacks),
        itemType: 'packed',
        unit: 'piece',
        price: 10.0,
        mrp: const Value(10.0),
        gstRate: const Value(18.0),
        hsnCode: const Value('1905'),
        stockQty: const Value(80.0),
        reorderLevel: const Value(15.0),
        createdAt: now,
        updatedAt: now,
      ),
      ProductsCompanion.insert(
        id: const Uuid().v4(),
        barcode: const Value('8901030000065'),
        nameEn: 'Dettol Original Germ Protection Soap 75g',
        nameHi: const Value('डेटॉल ओरिजिनल साबुन 75 ग्राम'),
        categoryId: Value(catPersonalCare),
        itemType: 'packed',
        unit: 'piece',
        price: 38.0,
        mrp: const Value(40.0),
        gstRate: const Value(18.0),
        hsnCode: const Value('3401'),
        stockQty: const Value(3.0), // Low stock alert simulation!
        reorderLevel: const Value(8.0),
        createdAt: now,
        updatedAt: now,
      ),
      ProductsCompanion.insert(
        id: const Uuid().v4(),
        barcode: const Value('8901030000072'),
        nameEn: 'Taj Mahal Tea 250g Box',
        nameHi: const Value('ताज महल चाय 250 ग्राम'),
        categoryId: Value(catDairy),
        itemType: 'packed',
        unit: 'piece',
        price: 160.0,
        mrp: const Value(175.0),
        gstRate: const Value(5.0),
        hsnCode: const Value('0902'),
        stockQty: const Value(4.0), // Low stock alert simulation!
        reorderLevel: const Value(6.0),
        createdAt: now,
        updatedAt: now,
      ),

      // Loose Commodities (Weight-based)
      ProductsCompanion.insert(
        id: const Uuid().v4(),
        barcode: const Value(null),
        nameEn: 'Sugar (Loose Chini)',
        nameHi: const Value('चीनी (खुली)'),
        categoryId: Value(catStaples),
        itemType: 'loose',
        unit: 'kg',
        price: 44.0,
        mrp: const Value(48.0),
        gstRate: const Value(0.0),
        hsnCode: const Value('1701'),
        stockQty: const Value(85.5),
        reorderLevel: const Value(20.0),
        createdAt: now,
        updatedAt: now,
      ),
      ProductsCompanion.insert(
        id: const Uuid().v4(),
        barcode: const Value(null),
        nameEn: 'Toor Dal Desi (Loose)',
        nameHi: const Value('तूर दाल देसी (खुली)'),
        categoryId: Value(catStaples),
        itemType: 'loose',
        unit: 'kg',
        price: 165.0,
        mrp: const Value(180.0),
        gstRate: const Value(0.0),
        hsnCode: const Value('0713'),
        stockQty: const Value(42.0),
        reorderLevel: const Value(15.0),
        createdAt: now,
        updatedAt: now,
      ),
      ProductsCompanion.insert(
        id: const Uuid().v4(),
        barcode: const Value(null),
        nameEn: 'India Gate Basmati Rice (Loose)',
        nameHi: const Value('बासमती चावल (खुला)'),
        categoryId: Value(catStaples),
        itemType: 'loose',
        unit: 'kg',
        price: 110.0,
        mrp: const Value(125.0),
        gstRate: const Value(0.0),
        hsnCode: const Value('1006'),
        stockQty: const Value(65.0),
        reorderLevel: const Value(20.0),
        createdAt: now,
        updatedAt: now,
      ),
      ProductsCompanion.insert(
        id: const Uuid().v4(),
        barcode: const Value(null),
        nameEn: 'Fresh Potatoes (Aloo)',
        nameHi: const Value('ताज़ा आलू'),
        categoryId: Value(catVegetables),
        itemType: 'loose',
        unit: 'kg',
        price: 30.0,
        mrp: const Value(35.0),
        gstRate: const Value(0.0),
        hsnCode: const Value('0701'),
        stockQty: const Value(120.0),
        reorderLevel: const Value(30.0),
        createdAt: now,
        updatedAt: now,
      ),
      ProductsCompanion.insert(
        id: const Uuid().v4(),
        barcode: const Value(null),
        nameEn: 'Red Onions (Pyaaz)',
        nameHi: const Value('लाल प्याज़'),
        categoryId: Value(catVegetables),
        itemType: 'loose',
        unit: 'kg',
        price: 45.0,
        mrp: const Value(50.0),
        gstRate: const Value(0.0),
        hsnCode: const Value('0703'),
        stockQty: const Value(80.0),
        reorderLevel: const Value(25.0),
        createdAt: now,
        updatedAt: now,
      ),
    ];

    for (final p in productsList) {
      await db.into(db.products).insert(p);
    }

    // Sample purchase prices (~14% margin) so the profit report has numbers.
    await db.customStatement('UPDATE products SET cost_price = ROUND(price * 0.86, 1)');

    // 3. Khata Customers (accounts opened ~5 weeks ago, before the sample bills) with realistic Indian names & contact numbers
    final customerSince = DateTime.now().subtract(const Duration(days: 36)).millisecondsSinceEpoch;
    final cust1 = const Uuid().v4();
    final cust2 = const Uuid().v4();
    final cust3 = const Uuid().v4();

    await db.into(db.customers).insert(
          CustomersCompanion.insert(
            id: cust1,
            name: 'Ramesh Kumar (Sharma Ji)',
            phone: const Value('9810123456'),
            address: const Value('House #42, Lane 3, Subhash Nagar'),
            openingBalance: const Value(850.0),
            createdAt: customerSince,
          ),
        );

    await db.into(db.customers).insert(
          CustomersCompanion.insert(
            id: cust2,
            name: 'Anita Devi (Masterji)',
            phone: const Value('9876543210'),
            address: const Value('Flat 102, Shanti Enclave'),
            openingBalance: const Value(1420.0),
            createdAt: customerSince,
          ),
        );

    await db.into(db.customers).insert(
          CustomersCompanion.insert(
            id: cust3,
            name: 'Sunil Verma (Electrician)',
            phone: const Value('9911223344'),
            address: const Value('Shop #8, Main Market Road'),
            openingBalance: const Value(0.0),
            createdAt: customerSince,
          ),
        );

    // 4. A week of sample bills and expenses, so Home and Reports look alive.
    await _addSampleSales(db, customerIds: [cust1, cust2]);

    // 5. Default Shop & Printer Settings (sample values, editable in Settings).
    // insertOrIgnore so a shop's own saved profile is never overwritten.
    const defaults = {
      'shop_name': 'Gupta Kirana & General Store',
      'shop_name_hi': 'गुप्ता किराना एवं जनरल स्टोर',
      'shop_address': 'Plot 14, Main Mandi Road, Ghaziabad',
      'shop_address_hi': 'प्लॉट 14, मेन मंडी रोड, गाजियाबाद',
      'shop_phone': '9811234567',
      'gstin': '07AAAAA0000A1Z5',
      'upi_id': '',
      'paper_width': '58mm',
      'bill_footer': 'Thank You! Visit Again | No exchange on loose goods',
      'bill_footer_hi': 'धन्यवाद! फिर पधारें | खुले सामान की कोई वापसी नहीं',
    };
    await db.batch((b) {
      b.insertAll(
        db.settings,
        [for (final e in defaults.entries) SettingsCompanion.insert(key: e.key, value: e.value)],
        mode: InsertMode.insertOrIgnore,
      );
    });
  }

  /// About a week of realistic bills (busier at weekends, a few today) plus
  /// some expenses. Deterministic so tests and demos look the same every time.
  static Future<void> _addSampleSales(AppDatabase db, {required List<String> customerIds}) async {
    final rnd = Random(42);
    final products = await db.select(db.products).get();
    if (products.isEmpty) return;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final fy = AppDatabase.getCurrentFinancialYear(now);
    var invoiceNo = await db.getNextInvoiceNumber(fy, 'non_gst');

    // ~5 weeks of history so "this week", "this month" and "last month" all have data.
    await db.transaction(() async {
      for (var daysAgo = 34; daysAgo >= 0; daysAgo--) {
        final day = today.subtract(Duration(days: daysAgo));
        final weekend = day.weekday >= DateTime.saturday;
        var bills = (weekend ? 22 : 15) + rnd.nextInt(6);
        if (daysAgo == 0) bills = 6; // today so far
        for (var b = 0; b < bills; b++) {
          // Shop hours 8am–9pm; today's bills stay in the past.
          var at = day.add(Duration(minutes: 8 * 60 + rnd.nextInt(13 * 60)));
          if (at.isAfter(now)) at = now.subtract(Duration(minutes: 5 + rnd.nextInt(120)));

          final lineCount = 2 + rnd.nextInt(4);
          final picked = <Product>{};
          while (picked.length < lineCount) {
            picked.add(products[rnd.nextInt(products.length)]);
          }
          var total = 0.0;
          final lines = <InvoiceItemsCompanion>[];
          final invoiceId = const Uuid().v4();
          for (final p in picked) {
            final qty = p.itemType == 'loose' ? (1 + rnd.nextInt(6)) * 0.5 : (1 + rnd.nextInt(4)).toDouble();
            final lineTotal = double.parse((qty * p.price).toStringAsFixed(2));
            total += lineTotal;
            lines.add(InvoiceItemsCompanion.insert(
              id: const Uuid().v4(),
              invoiceId: invoiceId,
              productId: Value(p.id),
              nameSnapshot: p.nameEn,
              qty: qty,
              unit: p.unit,
              rate: p.price,
              lineTotal: lineTotal,
              costSnapshot: Value(p.costPrice),
            ));
          }
          final rounded = total.roundToDouble();
          // Mostly cash/UPI; small bills now and then go on udhaar.
          final roll = rnd.nextInt(25);
          final mode = roll < 12 ? 'cash' : (roll < 24 ? 'upi' : (total < 700 ? 'credit' : 'upi'));
          final credit = mode == 'credit';
          await db.into(db.invoices).insert(InvoicesCompanion.insert(
                id: invoiceId,
                invoiceNo: invoiceNo++,
                financialYear: fy,
                invoiceType: 'non_gst',
                customerId: Value(credit ? customerIds[rnd.nextInt(customerIds.length)] : null),
                subtotal: total,
                roundOff: Value(double.parse((rounded - total).toStringAsFixed(2))),
                total: rounded,
                paymentMode: mode,
                amountPaid: credit ? 0 : rounded,
                amountDue: Value(credit ? rounded : 0),
                createdAt: at.millisecondsSinceEpoch,
              ));
          for (final l in lines) {
            await db.into(db.invoiceItems).insert(l);
          }
        }
      }
    });

    // Customers pay back most of their udhaar every week or so.
    for (final customerId in customerIds) {
      final dues = await (db.select(db.invoices)
            ..where((i) => i.customerId.equals(customerId) & i.paymentMode.equals('credit')))
          .get();
      final given = dues.fold<double>(0, (sum, i) => sum + i.amountDue);
      const weeks = [27, 20, 13, 6];
      for (final daysAgo in weeks) {
        final amount = ((given * 0.8 / weeks.length) / 10).round() * 10.0;
        if (amount <= 0) continue;
        await db.into(db.payments).insert(PaymentsCompanion.insert(
              id: const Uuid().v4(),
              customerId: customerId,
              amount: amount,
              mode: rnd.nextBool() ? 'cash' : 'upi',
              type: 'collection',
              createdAt: today.subtract(Duration(days: daysAgo)).add(const Duration(hours: 18)).millisecondsSinceEpoch,
            ));
      }
    }

    // Last month's regular bills, plus small expenses so far this month.
    final lastMonth = DateTime(now.year, now.month - 1, 1);
    final expenses = [
      ('rent', 6000.0, lastMonth),
      ('electricity', 1450.0, DateTime(lastMonth.year, lastMonth.month, 10)),
      ('wages', 5000.0, DateTime(lastMonth.year, lastMonth.month, 28)),
      ('transport', 350.0, DateTime(lastMonth.year, lastMonth.month, 15)),
      ('tea', 60.0, today),
      ('transport', 200.0, today),
    ];
    for (final e in expenses) {
      final at = e.$3;
      await db.into(db.expenses).insert(ExpensesCompanion.insert(
            id: const Uuid().v4(),
            category: e.$1,
            amount: e.$2,
            spentAt: at.add(const Duration(hours: 12)).millisecondsSinceEpoch,
            createdAt: now.millisecondsSinceEpoch,
          ));
    }
  }
}
