import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sirrah/config/brand_config.dart';
import 'package:sirrah/providers/repo_providers/product_repo_provider.dart';
import 'package:sirrah/providers/store_provider.dart';
import 'package:sirrah/screens/product_detail_screen.dart';
import '../models/product_model.dart';
import 'journal_view.dart';
import 'sirrah_footer.dart';

class DesktopCatalogView extends ConsumerWidget {
  final String activeCategory;
  final ValueChanged<String>? onCategoryChanged;
  final VoidCallback? onOpenBag;
  final VoidCallback? onOpenVipModal;
  final VoidCallback? onOpenJournal;

  const DesktopCatalogView({
    super.key,
    required this.activeCategory,
    this.onCategoryChanged,
    this.onOpenBag,
    this.onOpenVipModal,
    this.onOpenJournal,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (activeCategory == 'bags' || activeCategory == 'shoes') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDesktopCategoryStrip(),
          _buildComingSoonPreview(activeCategory),
          const SizedBox(height: 60),
          const SirrahFooter(),
        ],
      );
    }

    final catalogAsync = activeCategory == 'all'
        ? ref.watch(liveCatalogStreamProvider)
        : ref.watch(productByCategoryStreamProvider(activeCategory));

    return catalogAsync.when(
      loading: () => const SizedBox(
        height: 450,
        child: Center(child: CircularProgressIndicator(color: Colors.black)),
      ),
      error: (err, stack) => SizedBox(
        height: 400,
        child: Center(child: Text('DATABASE CONNECTION FAILURE: $err')),
      ),
      data: (products) {
        final topProducts =
            products.length > 8 ? products.sublist(0, 8) : products;
        final remainingProducts =
            products.length > 8 ? products.sublist(8) : <ProductModel>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCampaignBanner(
              height: 540,
              imageUrl: BrandConfig.heroBannerUrl,
              eyebrow: 'SIRRAH // CURATED PRE-LOVED ARCHIVE',
              headline: 'WINTER DROP — ARCHIVE 01',
              subtitle:
                  '60 handpicked 1-of-1 European & contemporary pieces in 10/10 pristine condition. Zero restocks.',
              ctaLabel: 'EXPLORE OUTERWEAR',
              onPressed: () => onCategoryChanged?.call('outerwear'),
            ),

            _buildDesktopCategoryStrip(),

            if (products.isEmpty)
              const SizedBox(
                height: 280,
                child: Center(
                  child: Text(
                    'NO ARCHIVE ARTIFACTS IN THIS COLLECTION.',
                    style: TextStyle(letterSpacing: 2, fontSize: 12),
                  ),
                ),
              )
            else ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(40, 32, 40, 20),
                child: _buildGrid(topProducts),
              ),
              if (remainingProducts.isNotEmpty) ...[
                const SizedBox(height: 30),
                _buildMidEditorialBanner(),
                HomeShopTheLookStrip(
                  onOpenJournal: onOpenJournal ?? () {},
                  onOpenBag: onOpenBag ?? () {},
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: _buildGrid(remainingProducts),
                ),
              ],
            ],

            const SizedBox(height: 70),
            _buildEditorialPillarsRow(),
            const SirrahFooter(),
          ],
        );
      },
    );
  }

  Widget _buildComingSoonPreview(String category) {
    final bool isBags = category == 'bags';
    final List<Map<String, String>> previews = isBags
        ? [
            {
              'title': 'ARCHIVAL LEATHER SHOULDER BAG',
              'tag': 'DROP 02 // PREVIEW',
            },
            {
              'title': 'MINIMALIST NYLON CROSSBODY',
              'tag': 'DROP 02 // PREVIEW',
            },
            {'title': 'STRUCTURED VINTAGE TOTE', 'tag': 'DROP 02 // PREVIEW'},
            {
              'title': 'Y2K MINI BAGUETTE SILHOUETTE',
              'tag': 'DROP 02 // PREVIEW',
            },
          ]
        : [
            {
              'title': 'CHUNKY DERBY LEATHER LOAFERS',
              'tag': 'DROP 02 // PREVIEW',
            },
            {'title': 'SQUARE-TOE ANKLE BOOTS', 'tag': 'DROP 02 // PREVIEW'},
            {
              'title': 'MINIMALIST ARCHIVAL RUNNERS',
              'tag': 'DROP 02 // PREVIEW',
            },
            {'title': 'VINTAGE BUCKLED MULES', 'tag': 'DROP 02 // PREVIEW'},
          ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 40, 40, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isBags
                ? 'DROP 02 PREVIEW — ARCHIVE BAGS'
                : 'DROP 02 PREVIEW — ARCHIVE FOOTWEAR',
            style: const TextStyle(
              fontSize: 22,
              letterSpacing: 2,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Expanding soon beyond apparel. Join the VIP Drop List below for early access.',
            style: TextStyle(color: Colors.black54, fontSize: 13),
          ),
          const SizedBox(height: 28),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: previews.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 20,
              mainAxisSpacing: 32,
              childAspectRatio: 0.72,
            ),
            itemBuilder: (context, i) {
              final item = previews[i];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        Container(
                          width: double.infinity,
                          color: const Color(0xFFF5F5F5),
                          child: Center(
                            child: Icon(
                              isBags
                                  ? Icons.shopping_bag_outlined
                                  : Icons.directions_walk_outlined,
                              size: 46,
                              color: Colors.black26,
                            ),
                          ),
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
                            child: const Text(
                              'COMING SOON',
                              style: TextStyle(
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
                  const SizedBox(height: 12),
                  Text(
                    item['title']!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item['tag']!,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.black45,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: onOpenVipModal,
                    child: const Text(
                      'NOTIFY ME →',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCampaignBanner({
    required double height,
    required String imageUrl,
    required String eyebrow,
    required String headline,
    required String subtitle,
    required String ctaLabel,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: double.infinity,
      height: height,
      color: const Color(0xFF111111),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl.isNotEmpty)
            Image.network(
              BrandConfig.optimizedImageUrl(imageUrl, width: 1600),
              fit: BoxFit.cover,
              alignment: const Alignment(0, -0.35),
            )
          else
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0A0A0A), Color(0xFF262626)],
                ),
              ),
            ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.10),
                  Colors.black.withValues(alpha: 0.55),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 48),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    letterSpacing: 3,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  headline,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    letterSpacing: 2.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                ElevatedButton(
                  onPressed: onPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 18,
                    ),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                  ),
                  child: Text(
                    ctaLabel,
                    style: const TextStyle(
                      fontSize: 11,
                      letterSpacing: 2,
                      fontWeight: FontWeight.bold,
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

  Widget _buildMidEditorialBanner() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              width: double.infinity,
              color: const Color(0xFF141414),
              child: BrandConfig.midCampaignBannerUrl.isNotEmpty
                  ? Image.network(
                      BrandConfig.optimizedImageUrl(
                        BrandConfig.midCampaignBannerUrl,
                        width: 1600,
                      ),
                      fit: BoxFit.cover,
                    )
                  : const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'NO RESTOCKS. NO DUPLICATES.\nDROP 01 WINTER ARCHIVE.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            height: 1.4,
                            letterSpacing: 4,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(40, 26, 40, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'ONCE CLAIMED, IT’S ARCHIVED.',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 24,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Every SIRRAH piece is hand-selected pre-loved archive — steamed, quality-verified 10/10, and never repeated.',
                style: TextStyle(color: Colors.black87, fontSize: 13),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: onOpenJournal,
                child: const Text(
                  'OPEN STYLING JOURNAL',
                  style: TextStyle(fontSize: 11, letterSpacing: 2),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopCategoryStrip() {
    const categories = [
      {'label': 'ALL ARCHIVE', 'key': 'all'},
      {'label': 'OUTERWEAR & KNITS', 'key': 'outerwear'},
      {'label': 'BOTTOMS', 'key': 'bottoms'},
      {'label': 'ACCESSORIES', 'key': 'accessories'},
      {'label': 'BAGS (NEXT DROP)', 'key': 'bags'},
      {'label': 'SHOES (NEXT DROP)', 'key': 'shoes'},
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        children: categories.map((cat) {
          final isActive = activeCategory == cat['key'];
          return InkWell(
            onTap: () => onCategoryChanged?.call(cat['key']!),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: isActive ? Colors.black : Colors.white,
                border: Border.all(
                  color: isActive ? Colors.black : Colors.grey.shade300,
                ),
              ),
              child: Text(
                cat['label']!,
                style: TextStyle(
                  color: isActive ? Colors.white : Colors.black87,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildGrid(List<ProductModel> products) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 20,
        mainAxisSpacing: 40,
        childAspectRatio: 0.68,
      ),
      itemBuilder: (context, index) =>
          _DesktopProductCard(product: products[index], onOpenBag: onOpenBag),
    );
  }

  Widget _buildEditorialPillarsRow() {
    final tiles = [
      {
        'title': '1-OF-1 PRE-LOVED',
        'sub': 'HANDPICKED • 10/10 CONDITION',
        'cat': 'all',
        'img': BrandConfig.tile1ImageUrl,
      },
      {
        'title': 'THE STYLING JOURNAL',
        'sub': 'SHOP CURATED WINTER LOOKS',
        'cat': 'journal',
        'img': BrandConfig.tile2ImageUrl,
      },
      {
        'title': 'DROP 02 PREVIEW',
        'sub': 'BAGS & FOOTWEAR COMING SOON',
        'cat': 'bags',
        'img': BrandConfig.tile3ImageUrl,
      },
    ];

    return Row(
      children: tiles.map((tile) {
        final String imgUrl = tile['img'] ?? '';
        return Expanded(
          child: InkWell(
            onTap: () {
              if (tile['cat'] == 'journal') {
                onOpenJournal?.call();
              } else {
                onCategoryChanged?.call(tile['cat']!);
              }
            },
            child: Container(
              height: 240,
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                border: Border(right: BorderSide(color: Colors.grey.shade800)),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (imgUrl.isNotEmpty)
                    Image.network(
                      BrandConfig.optimizedImageUrl(imgUrl, width: 900),
                      fit: BoxFit.cover,
                    ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.08),
                          Colors.black.withValues(alpha: 0.78),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tile['sub']!,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          tile['title']!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _DesktopProductCard extends ConsumerStatefulWidget {
  final ProductModel product;
  final VoidCallback? onOpenBag;

  const _DesktopProductCard({required this.product, this.onOpenBag});

  @override
  ConsumerState<_DesktopProductCard> createState() =>
      _DesktopProductCardState();
}

class _DesktopProductCardState extends ConsumerState<_DesktopProductCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final wishlist = ref.watch(wishlistProvider);
    final bool isLiked = wishlist.contains(product.id);

    final String? displayImage = product.images.isEmpty
        ? null
        : (_hovered && product.images.length > 1
            ? product.images[1]
            : product.images.first);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductDetailsScreen(
                product: product,
                onOpenBag: widget.onOpenBag,
              ),
            ),
          );
        },
        overlayColor: WidgetStateProperty.all(Colors.transparent),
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
                    child: displayImage != null
                        ? Image.network(
                            BrandConfig.optimizedImageUrl(
                              displayImage,
                              width: 650,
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
                      top: 12,
                      left: 12,
                      child: Container(
                        color: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        child: const Text(
                          'SOLD OUT',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: InkWell(
                      onTap: () => ref
                          .read(wishlistProvider.notifier)
                          .toggle(product.id),
                      child: Icon(
                        isLiked
                            ? Icons.favorite
                            : Icons.favorite_border_outlined,
                        color: Colors.black,
                        size: 20,
                      ),
                    ),
                  ),
                  if (_hovered && !product.isSoldOut)
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      child: Container(
                        color: Colors.white.withValues(alpha: 0.95),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: const Center(
                          child: Text(
                            'QUICKSHOP — 1 OF 1',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 10,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              product.title.toUpperCase(),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 12,
                    letterSpacing: 0.8,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              'CONDITION: ${product.condition}',
              style: const TextStyle(
                color: Colors.black45,
                fontSize: 10,
                letterSpacing: 0.8,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                if (product.originalPrice > product.price) ...[
                  Text(
                    'PKR ${product.originalPrice}',
                    style: const TextStyle(
                      color: Colors.black38,
                      fontSize: 12,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  product.isSoldOut ? 'SOLD OUT' : 'PKR ${product.price}',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: product.isSoldOut ? Colors.black45 : Colors.black,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}