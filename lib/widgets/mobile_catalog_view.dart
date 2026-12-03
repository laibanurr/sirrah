import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sirrah/config/brand_config.dart';
import 'package:sirrah/providers/repo_providers/product_repo_provider.dart';
import 'package:sirrah/providers/store_provider.dart';
import 'package:sirrah/screens/product_detail_screen.dart';
import '../models/product_model.dart';
import 'journal_view.dart';
import 'sirrah_footer.dart';

class MobileCatalogView extends ConsumerWidget {
  final String activeCategory;
  final ValueChanged<String>? onCategoryChanged;
  final VoidCallback? onOpenBag;
  final VoidCallback? onOpenJournal;

  const MobileCatalogView({
    super.key,
    required this.activeCategory,
    this.onCategoryChanged,
    this.onOpenBag,
    this.onOpenJournal,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (activeCategory == 'bags' || activeCategory == 'shoes') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMobileComingSoon(activeCategory),
          const SizedBox(height: 40),
          const SirrahFooter(),
        ],
      );
    }

    final catalogAsync = activeCategory == 'all'
        ? ref.watch(liveCatalogStreamProvider)
        : ref.watch(productByCategoryStreamProvider(activeCategory));

    return catalogAsync.when(
      loading: () => const SizedBox(
        height: 300,
        child: Center(child: CircularProgressIndicator(color: Colors.black)),
      ),
      error: (err, stack) => SizedBox(
        height: 300,
        child: Center(child: Text('DATABASE CONNECTION FAILURE: $err')),
      ),
      data: (products) {
        if (products.isEmpty) {
          return const SizedBox(
            height: 280,
            child: Center(
              child: Text(
                'NEXT DROP COMING SOON',
                style: TextStyle(letterSpacing: 1.5, fontSize: 12),
              ),
            ),
          );
        }

        final firstBatch =
            products.length > 6 ? products.sublist(0, 6) : products;
        final restBatch =
            products.length > 6 ? products.sublist(6) : <ProductModel>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 300,
              color: const Color(0xFF111111),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (BrandConfig.heroBannerUrl.isNotEmpty)
                    Image.network(BrandConfig.heroBannerUrl, fit: BoxFit.cover),
                  Container(color: Colors.black.withValues(alpha: 0.3)),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'SIRRAH // CURATED PRE-LOVED ARCHIVE',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 9,
                            letterSpacing: 2.2,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'WINTER DROP — ARCHIVE 01',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            letterSpacing: 1.8,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '1-OF-1 ARCHIVAL PIECES',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: 16,
                          letterSpacing: 1.5,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Handpicked European & contemporary pieces in 10/10 pristine condition.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.black87,
                          fontSize: 12,
                        ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: _buildMobileGrid(context, ref, firstBatch),
            ),

            if (restBatch.isNotEmpty) ...[
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Container(
                    color: const Color(0xFF141414),
                    child: BrandConfig.midCampaignBannerUrl.isNotEmpty
                        ? Image.network(
                            BrandConfig.midCampaignBannerUrl,
                            fit: BoxFit.cover,
                          )
                        : const Center(
                            child: Text(
                              'NO RESTOCKS.\nONCE CLAIMED, IT’S ARCHIVED.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                height: 1.4,
                                letterSpacing: 2,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 16, 15, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'WINTER LAYERING & LOOKBOOK',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: onOpenJournal,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                      ),
                      child: const Text(
                        'OPEN STYLING JOURNAL',
                        style: TextStyle(fontSize: 10, letterSpacing: 1.5),
                      ),
                    ),
                  ],
                ),
              ),
              HomeShopTheLookStrip(
                isMobile: true,
                onOpenJournal: onOpenJournal ?? () {},
                onOpenBag: onOpenBag ?? () {},
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: _buildMobileGrid(context, ref, restBatch),
              ),
            ],

            const SizedBox(height: 50),
            const SirrahFooter(),
          ],
        );
      },
    );
  }

  Widget _buildMobileComingSoon(String cat) {
    final bool isBags = cat == 'bags';
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isBags
                ? 'DROP 02 — ARCHIVE BAGS'
                : 'DROP 02 — ARCHIVE FOOTWEAR',
            style: const TextStyle(
              fontSize: 17,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Coming soon. Join our VIP Drop List below for early access.',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 4,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 20,
              childAspectRatio: 0.78,
            ),
            itemBuilder: (_, i) => Container(
              color: const Color(0xFFF5F5F5),
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    color: Colors.black,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: const Text(
                      'COMING SOON',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        letterSpacing: 1,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Center(
                    child: Icon(
                      isBags
                          ? Icons.shopping_bag_outlined
                          : Icons.directions_walk_outlined,
                      size: 36,
                      color: Colors.black26,
                    ),
                  ),
                  const Text(
                    'DROP 02 PREVIEW',
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileGrid(
    BuildContext context,
    WidgetRef ref,
    List<ProductModel> products,
  ) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 28,
        childAspectRatio: 0.62,
      ),
      itemBuilder: (context, index) =>
          _buildMobileProductCard(context, ref, products[index]),
    );
  }

  Widget _buildMobileProductCard(
    BuildContext context,
    WidgetRef ref,
    ProductModel product,
  ) {
    final isLiked = ref.watch(wishlistProvider).contains(product.id);

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailsScreen(
              product: product,
              onOpenBag: onOpenBag,
            ),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  color: const Color(0xFFF5F5F5),
                  padding: const EdgeInsets.all(6),
                  child: product.images.isNotEmpty
                      ? Image.network(
                          BrandConfig.optimizedImageUrl(
                            product.images.first,
                            width: 550,
                          ),
                          fit: BoxFit.contain,
                        )
                      : const Center(
                          child: Icon(
                            Icons.photo_size_select_actual_outlined,
                            color: Colors.black12,
                          ),
                        ),
                ),
                if (product.isSoldOut)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      color: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      child: const Text(
                        'SOLD OUT',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          letterSpacing: 1,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: InkWell(
                    onTap: () =>
                        ref.read(wishlistProvider.notifier).toggle(product.id),
                    child: Icon(
                      isLiked
                          ? Icons.favorite
                          : Icons.favorite_border_outlined,
                      color: Colors.black,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            product.title.toUpperCase(),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: 11,
                  letterSpacing: 0.5,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            'CONDITION: ${product.condition}',
            style: const TextStyle(
              color: Colors.black45,
              fontSize: 9,
              letterSpacing: 0.4,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            product.isSoldOut ? 'SOLD OUT' : 'PKR ${product.price}',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
          ),
        ],
      ),
    );
  }
}