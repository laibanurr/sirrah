import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sirrah/config/brand_config.dart';
import 'package:sirrah/data/journal_looks.dart';
import 'package:sirrah/models/product_model.dart';
import 'package:sirrah/providers/repo_providers/product_repo_provider.dart';
import 'package:sirrah/providers/store_provider.dart';
import 'package:sirrah/screens/product_detail_screen.dart';
import 'package:sirrah/widgets/mobile_category_bar.dart';
import 'package:sirrah/widgets/mobile_header.dart';
import 'package:sirrah/widgets/sirrah_footer.dart';

ProductModel _makeProduct({
  String id = 'sirrah_001',
  String title = 'Test Archive Jacket',
  int price = 2200,
  int originalPrice = 6500,
  String category = 'outerwear',
  bool isSoldOut = false,
  bool isComingSoon = false,
  int chest = 24,
  int length = 26,
}) {
  return ProductModel(
    id: id,
    title: title,
    description: '100% cotton heavy archive knit.',
    category: category,
    price: price,
    originalPrice: originalPrice,
    condition: '10/10 — Archive Pristine',
    images: const [],
    isSoldOut: isSoldOut,
    isComingSoon: isComingSoon,
    createdAt: DateTime(2026, 11, 28),
    measurements: MeasurementModel(chest: chest, length: length),
  );
}

void main() {
  group('1. ProductModel & Measurements Parsing', () {
    test(
      'parses Firestore map safely including doubles and missing fields',
      () {
        final now = DateTime(2026, 11, 28);
        final model = ProductModel.fromFirestore({
          'title': 'H&M Sweater',
          'description': 'Warm camel rib knit',
          'category': 'outerwear',
          'price': 1950.0,
          'originalPrice': 4800,
          'condition': '10/10',
          'images': ['https://example.com/1.webp'],
          'isSoldOut': false,
          'isComingSoon': false,
          'createdAt': Timestamp.fromDate(now),
          'measurements': {'chest': 22.5, 'length': 25},
        }, 'sirrah_009');

        expect(model.id, 'sirrah_009');
        expect(model.price, 1950);
        expect(model.measurements.chest, 22);
        expect(model.measurements.length, 25);
        expect(model.measurements.waist, 0);
        expect(model.isSoldOut, isFalse);
      },
    );
  });

  group('2. 1-of-1 Bag & Wishlist Rules', () {
    test('blocks duplicate 1-of-1 item, sold-out, and coming-soon items', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final bag = container.read(bagProvider.notifier);
      final jacket = _makeProduct(id: 'sirrah_037');
      final soldOutCoat = _makeProduct(id: 'sirrah_045', isSoldOut: true);
      final comingBag = _makeProduct(id: 'bag_001', isComingSoon: true);

   
      expect(bag.addItem(jacket), isTrue);
      expect(container.read(bagProvider).length, 1);

      expect(bag.addItem(jacket), isFalse);
      expect(container.read(bagProvider).length, 1);

      expect(bag.addItem(soldOutCoat), isFalse);
      expect(bag.addItem(comingBag), isFalse);
      expect(container.read(bagProvider).length, 1);

      bag.removeItem('sirrah_037');
      expect(container.read(bagProvider), isEmpty);
    });

    test('wishlist toggles items cleanly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final wishlist = container.read(wishlistProvider.notifier);
      wishlist.toggle('sirrah_004');
      expect(container.read(wishlistProvider).contains('sirrah_004'), isTrue);

      wishlist.toggle('sirrah_004');
      expect(container.read(wishlistProvider).contains('sirrah_004'), isFalse);
    });
  });

  group('3. Delivery Fee & Cloudinary URL Optimization', () {
    test('delivery fee is PKR 250 under 5000 and FREE at/above 5000', () {
      int calcFee(int subtotal) => subtotal >= BrandConfig.freeDeliveryThreshold
          ? 0
          : BrandConfig.codDeliveryFee;

      expect(calcFee(2200), 250);
      expect(calcFee(4999), 250);
      expect(calcFee(5000), 0);
      expect(calcFee(18500), 0);
    });

    test('optimizes Cloudinary URLs once without corrupting other URLs', () {
      const raw =
          'https://res.cloudinary.com/demo/image/upload/v123/sirrah_products/jacket.png';
      final optimized = BrandConfig.optimizedImageUrl(raw, width: 650);

      expect(
        optimized,
        'https://res.cloudinary.com/demo/image/upload/w_650,q_auto,f_auto/v123/sirrah_products/jacket.png',
      );
      expect(BrandConfig.optimizedImageUrl(optimized, width: 650), optimized);

      const nonCloudinary = 'https://example.com/photo.png';
      expect(BrandConfig.optimizedImageUrl(nonCloudinary), nonCloudinary);
    });
  });

  group('4. Journal Looks Data Integrity', () {
    test('all 4 journal looks have valid cover URLs and product IDs', () {
      expect(sirrahJournalLooks.length, 4);
      for (final look in sirrahJournalLooks) {
        expect(look.customCoverImageUrl.startsWith('https://'), isTrue);
        expect(look.productIds.length, greaterThanOrEqualTo(2));
      }
      expect(
        sirrahJournalLooks.first.productIds,
        containsAll(['sirrah_045', 'sirrah_013', 'sirrah_054']),
      );
    });
  });

  group('5. Mobile & Desktop UI Widget Tests (Zero Overflow)', () {
    testWidgets('MobileHeader, CategoryBar & Footer fit iPhone 16 (393px)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    MobileHeader(activeView: 'home', onViewChanged: (_) {}),
                    MobileCategoryBar(
                      selectedCategory: 'all',
                      onCategoryChanged: (_) {},
                    ),
                    const SizedBox(height: 40),
                    const SirrahFooter(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('SIRRAH'), findsWidgets);
      expect(find.text('JOURNAL'), findsOneWidget);
      expect(find.text('JOIN THE ARCHIVE'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'ProductDetailsScreen shows real measurements & Add to Bag works',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final testProduct = _makeProduct(
          id: 'sirrah_001',
          title: 'H&M Chevron-Yoke Sweater',
          price: 1500,
          chest: 16,
          length: 20,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              liveCatalogStreamProvider.overrideWith(
                (ref) => Stream.value([testProduct]),
              ),
            ],
            child: MaterialApp(
              home: ProductDetailsScreen(product: testProduct),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('16 INCHES'), findsOneWidget);
        expect(find.text('20 INCHES'), findsOneWidget);
        expect(find.textContaining('COWHIDE LEATHER'), findsNothing);
        expect(find.text('ADD TO BAG — 1 AVAILABLE'), findsOneWidget);

        await tester.tap(find.text('ADD TO BAG — 1 AVAILABLE'));
        await tester.pump();

        expect(find.text('IN YOUR BAG — PROCEED TO CHECKOUT'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('Sold-out product disables Add to Bag button', (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final soldProduct = _makeProduct(isSoldOut: true);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            liveCatalogStreamProvider.overrideWith(
              (ref) => Stream.value([soldProduct]),
            ),
          ],
          child: MaterialApp(home: ProductDetailsScreen(product: soldProduct)),
        ),
      );
      await tester.pump();

      expect(find.text('SOLD OUT — ARCHIVED'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
