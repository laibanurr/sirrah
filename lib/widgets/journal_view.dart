import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sirrah/config/brand_config.dart';
import 'package:sirrah/data/journal_looks.dart';
import 'package:sirrah/models/product_model.dart';
import 'package:sirrah/providers/repo_providers/product_repo_provider.dart';
import 'package:sirrah/providers/store_provider.dart';
import 'package:sirrah/screens/product_detail_screen.dart';
import 'sirrah_footer.dart';

ProductModel? _findProduct(List<ProductModel> all, String id) {
  for (final p in all) {
    if (p.id == id) return p;
  }
  return null;
}

String _resolveLookImage(JournalLook look, List<ProductModel> all) {
  if (look.customCoverImageUrl.isNotEmpty) {
    return look.customCoverImageUrl;
  }
  final hero = _findProduct(all, look.heroProductId);
  if (hero == null || hero.images.isEmpty) return '';
  return hero.images.length > 2 ? hero.images[2] : hero.images.first;
}

class SirrahJournalView extends ConsumerWidget {
  final VoidCallback onBackToCatalog;
  final VoidCallback onOpenBag;

  const SirrahJournalView({
    super.key,
    required this.onBackToCatalog,
    required this.onOpenBag,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isDesktop = MediaQuery.of(context).size.width >= 900;
    final catalogAsync = ref.watch(liveCatalogStreamProvider);

    return catalogAsync.when(
      loading: () => const SizedBox(
        height: 400,
        child: Center(child: CircularProgressIndicator(color: Colors.black)),
      ),
      error: (err, _) => SizedBox(
        height: 300,
        child: Center(child: Text('Error loading journal: $err')),
      ),
      data: (allProducts) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              color: const Color(0xFF111111),
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 60 : 20,
                vertical: isDesktop ? 56 : 36,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'SIRRAH EDITORIAL // ISSUE 01',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 10,
                            letterSpacing: 2.2,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: onBackToCatalog,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          '← BACK TO CATALOG',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'THE STYLING JOURNAL',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isDesktop ? 36 : 24,
                      letterSpacing: 3.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: const Text(
                      'Shop full 1-of-1 winter pairings curated on our permanent lookbook cast. Every item below updates live as pieces are claimed.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 60 : 18,
                vertical: isDesktop ? 48 : 28,
              ),
              child: Column(
                children: sirrahJournalLooks.map((look) {
                  final lookProducts = look.productIds
                      .map((id) => _findProduct(allProducts, id))
                      .whereType<ProductModel>()
                      .toList();
                  final coverUrl = _resolveLookImage(look, allProducts);

                  return Padding(
                    padding: EdgeInsets.only(bottom: isDesktop ? 72 : 48),
                    child: isDesktop
                        ? _DesktopLookSpread(
                            look: look,
                            coverUrl: coverUrl,
                            products: lookProducts,
                            onOpenBag: onOpenBag,
                          )
                        : _MobileLookSpread(
                            look: look,
                            coverUrl: coverUrl,
                            products: lookProducts,
                            onOpenBag: onOpenBag,
                          ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),
            const SirrahFooter(),
          ],
        );
      },
    );
  }
}

class _DesktopLookSpread extends ConsumerWidget {
  final JournalLook look;
  final String coverUrl;
  final List<ProductModel> products;
  final VoidCallback onOpenBag;

  const _DesktopLookSpread({
    required this.look,
    required this.coverUrl,
    required this.products,
    required this.onOpenBag,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bag = ref.watch(bagProvider);
    final availableProducts = products.where((p) => !p.isSoldOut).toList();
    final int availableTotal =
        availableProducts.fold(0, (s, p) => s + p.price);

    return Container(
      padding: const EdgeInsets.only(bottom: 48),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: AspectRatio(
              aspectRatio: 3 / 4,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    color: const Color(0xFFF5F5F5),
                    padding: const EdgeInsets.all(14),
                    child: coverUrl.isNotEmpty
                        ? Image.network(
                            BrandConfig.optimizedImageUrl(
                              coverUrl,
                              width: 1000,
                            ),
                            fit: BoxFit.contain,
                          )
                        : const Center(
                            child: Icon(
                              Icons.photo_outlined,
                              size: 48,
                              color: Colors.black12,
                            ),
                          ),
                  ),
                  Positioned(
                    top: 16,
                    left: 16,
                    child: Container(
                      color: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Text(
                        look.number,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          letterSpacing: 2,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 48),
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  look.subtitle,
                  style: const TextStyle(
                    color: Colors.black45,
                    fontSize: 10,
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  look.title,
                  style: const TextStyle(
                    fontSize: 24,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  look.stylingNote,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 13,
                    height: 1.65,
                  ),
                ),
                const SizedBox(height: 26),
                const Text(
                  'SHOP PIECES IN THIS LOOK',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.8,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                ...products.map(
                  (p) => _ShopTheLookItemRow(
                    product: p,
                    isInBag: bag.any((b) => b.id == p.id),
                    onOpenBag: onOpenBag,
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: availableProducts.isEmpty
                        ? null
                        : () {
                            int addedCount = 0;
                            for (final p in availableProducts) {
                              if (ref.read(bagProvider.notifier).addItem(p)) {
                                addedCount++;
                              }
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: Colors.black,
                                content: Text(
                                  addedCount > 0
                                      ? 'ADDED $addedCount PIECE(S) FROM ${look.number} TO BAG'
                                      : 'ALL AVAILABLE PIECES ALREADY IN YOUR BAG',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                  ),
                                ),
                                action: SnackBarAction(
                                  label: 'OPEN BAG',
                                  textColor: Colors.white,
                                  onPressed: onOpenBag,
                                ),
                              ),
                            );
                          },
                    child: Text(
                      availableProducts.isEmpty
                          ? 'LOOK COMPLETELY SOLD OUT'
                          : 'ADD AVAILABLE LOOK TO BAG — PKR $availableTotal',
                      style: const TextStyle(fontSize: 11, letterSpacing: 1.8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileLookSpread extends ConsumerWidget {
  final JournalLook look;
  final String coverUrl;
  final List<ProductModel> products;
  final VoidCallback onOpenBag;

  const _MobileLookSpread({
    required this.look,
    required this.coverUrl,
    required this.products,
    required this.onOpenBag,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bag = ref.watch(bagProvider);
    final availableProducts = products.where((p) => !p.isSoldOut).toList();
    final int availableTotal =
        availableProducts.fold(0, (s, p) => s + p.price);

    return Container(
      padding: const EdgeInsets.only(bottom: 36),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                width: double.infinity,
                height: 390,
                color: const Color(0xFFF5F5F5),
                padding: const EdgeInsets.all(10),
                child: coverUrl.isNotEmpty
                    ? Image.network(
                        BrandConfig.optimizedImageUrl(coverUrl, width: 700),
                        fit: BoxFit.contain,
                      )
                    : const SizedBox(),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  color: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: Text(
                    look.number,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            look.subtitle,
            style: const TextStyle(
              color: Colors.black45,
              fontSize: 9,
              letterSpacing: 1.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            look.title,
            style: const TextStyle(
              fontSize: 18,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            look.stylingNote,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 12,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'IN THIS LOOK',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 225,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: products.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (ctx, i) {
                final p = products[i];
                final isInBag = bag.any((b) => b.id == p.id);
                return SizedBox(
                  width: 145,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductDetailsScreen(
                                product: p,
                                onOpenBag: onOpenBag,
                              ),
                            ),
                          ),
                          child: Container(
                            width: double.infinity,
                            color: const Color(0xFFF5F5F5),
                            padding: const EdgeInsets.all(6),
                            child: p.images.isNotEmpty
                                ? Image.network(
                                    BrandConfig.optimizedImageUrl(
                                      p.images.first,
                                      width: 400,
                                    ),
                                    fit: BoxFit.contain,
                                  )
                                : const SizedBox(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        p.title.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        p.isSoldOut ? 'SOLD OUT' : 'PKR ${p.price}',
                        style: const TextStyle(fontSize: 10),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: p.isSoldOut
                              ? null
                              : () {
                                  if (isInBag) {
                                    onOpenBag();
                                  } else {
                                    ref.read(bagProvider.notifier).addItem(p);
                                  }
                                },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            side: const BorderSide(color: Colors.black),
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.zero,
                            ),
                          ),
                          child: Text(
                            p.isSoldOut
                                ? 'SOLD OUT'
                                : isInBag
                                    ? 'IN BAG'
                                    : '+ ADD',
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: availableProducts.isEmpty
                  ? null
                  : () {
                      for (final p in availableProducts) {
                        ref.read(bagProvider.notifier).addItem(p);
                      }
                      onOpenBag();
                    },
              child: Text(
                availableProducts.isEmpty
                    ? 'LOOK SOLD OUT'
                    : 'SHOP ENTIRE LOOK — PKR $availableTotal',
                style: const TextStyle(fontSize: 10, letterSpacing: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopTheLookItemRow extends ConsumerWidget {
  final ProductModel product;
  final bool isInBag;
  final VoidCallback onOpenBag;

  const _ShopTheLookItemRow({
    required this.product,
    required this.isInBag,
    required this.onOpenBag,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailsScreen(
                  product: product,
                  onOpenBag: onOpenBag,
                ),
              ),
            ),
            child: Container(
              width: 64,
              height: 76,
              color: const Color(0xFFF5F5F5),
              padding: const EdgeInsets.all(4),
              child: product.images.isNotEmpty
                  ? Image.network(
                      BrandConfig.optimizedImageUrl(
                        product.images.first,
                        width: 260,
                      ),
                      fit: BoxFit.contain,
                    )
                  : const SizedBox(),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductDetailsScreen(
                    product: product,
                    onOpenBag: onOpenBag,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.isSoldOut ? 'SOLD OUT' : 'PKR ${product.price}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: product.isSoldOut ? Colors.black38 : Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          OutlinedButton(
            onPressed: product.isSoldOut
                ? null
                : () {
                    if (isInBag) {
                      onOpenBag();
                    } else {
                      ref.read(bagProvider.notifier).addItem(product);
                    }
                  },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              side: BorderSide(
                color: product.isSoldOut ? Colors.grey.shade300 : Colors.black,
              ),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
            ),
            child: Text(
              product.isSoldOut
                  ? 'SOLD OUT'
                  : isInBag
                      ? 'IN BAG'
                      : '+ BAG',
              style: TextStyle(
                color: product.isSoldOut ? Colors.black38 : Colors.black,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HomeShopTheLookStrip extends ConsumerWidget {
  final VoidCallback onOpenJournal;
  final VoidCallback onOpenBag;
  final bool isMobile;

  const HomeShopTheLookStrip({
    super.key,
    required this.onOpenJournal,
    required this.onOpenBag,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogAsync = ref.watch(liveCatalogStreamProvider);

    return catalogAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (allProducts) {
        final featuredLooks = sirrahJournalLooks.take(4).toList();

        return Container(
          margin: EdgeInsets.symmetric(
            horizontal: isMobile ? 15 : 40,
            vertical: isMobile ? 16 : 24,
          ),
          padding: EdgeInsets.all(isMobile ? 16 : 28),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade200),
            color: Colors.white,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SHOP THE LOOK // JOURNAL',
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 2,
                            color: Colors.black54,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'STYLING INSPIRATION',
                          style: TextStyle(
                            fontSize: isMobile ? 15 : 20,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: onOpenJournal,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'VIEW ALL ${sirrahJournalLooks.length} LOOKS →',
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 10,
                        letterSpacing: 1,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (isMobile)
                SizedBox(
                  height: 290,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: featuredLooks.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 14),
                    itemBuilder: (_, i) => SizedBox(
                      width: 180,
                      child: _HomeLookCard(
                        look: featuredLooks[i],
                        allProducts: allProducts,
                        onTap: onOpenJournal,
                      ),
                    ),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: featuredLooks.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 18,
                    childAspectRatio: 0.68,
                  ),
                  itemBuilder: (_, i) => _HomeLookCard(
                    look: featuredLooks[i],
                    allProducts: allProducts,
                    onTap: onOpenJournal,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _HomeLookCard extends StatelessWidget {
  final JournalLook look;
  final List<ProductModel> allProducts;
  final VoidCallback onTap;

  const _HomeLookCard({
    required this.look,
    required this.allProducts,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final coverUrl = _resolveLookImage(look, allProducts);
    final pieces = look.productIds
        .map((id) => _findProduct(allProducts, id))
        .whereType<ProductModel>()
        .toList();

    return InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  color: const Color(0xFFF5F5F5),
                  padding: const EdgeInsets.all(8),
                  child: coverUrl.isNotEmpty
                      ? Image.network(
                          BrandConfig.optimizedImageUrl(coverUrl, width: 650),
                          fit: BoxFit.contain,
                        )
                      : const SizedBox(),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    color: Colors.black,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Text(
                      look.number,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            look.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${pieces.length} PIECES • SHOP THIS LOOK →',
            style: const TextStyle(
              fontSize: 10,
              color: Colors.black54,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}