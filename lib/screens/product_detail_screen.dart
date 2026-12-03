import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sirrah/providers/store_provider.dart';
import '../config/brand_config.dart';
import '../data/journal_looks.dart';
import '../models/product_model.dart';
import '../providers/repo_providers/product_repo_provider.dart';
import '../widgets/sirrah_footer.dart';

class _MouseDragScrollBehavior extends MaterialScrollBehavior {
  const _MouseDragScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
      };
}

class ProductDetailsScreen extends ConsumerStatefulWidget {
  final ProductModel product;
  final VoidCallback? onOpenBag;

  const ProductDetailsScreen({
    super.key,
    required this.product,
    this.onOpenBag,
  });

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  int _activeImageIndex = 0;
  final PageController _imagePageController = PageController();

  @override
  void dispose() {
    _imagePageController.dispose();
    super.dispose();
  }

  void _goToImage(int index) {
    final total = widget.product.images.length;
    if (index < 0 || index >= total) return;
    _imagePageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 900;
    final bagItems = ref.watch(bagProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'SIRRAH // ${widget.product.category.toUpperCase()}',
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 12,
            letterSpacing: 3,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: InkWell(
              onTap: () {
                Navigator.pop(context);
                widget.onOpenBag?.call();
              },
              child: Row(
                children: [
                  const Icon(
                    Icons.shopping_bag_outlined,
                    color: Colors.black,
                    size: 21,
                  ),
                  if (bagItems.isNotEmpty) ...[
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      color: Colors.black,
                      child: Text(
                        '${bagItems.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
        shape: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1360),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 48 : 18,
                    vertical: isDesktop ? 36 : 20,
                  ),
                  child: isDesktop
                      ? _buildDesktopSplitLayout()
                      : _buildMobileStackedLayout(),
                ),
              ),
            ),
            const SizedBox(height: 50),
            const SirrahFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopSplitLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 6, child: _buildDesktopGalleryWithThumbnails()),
        const SizedBox(width: 56),
        Expanded(flex: 4, child: _buildProductSpecificationColumnPanel()),
      ],
    );
  }

  Widget _buildMobileStackedLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildProductImageCarouselFrame(height: 430, showArrows: false),
        const SizedBox(height: 28),
        _buildProductSpecificationColumnPanel(),
      ],
    );
  }

  Widget _buildDesktopGalleryWithThumbnails() {
    final images = widget.product.images;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (images.length > 1)
          SizedBox(
            width: 82,
            child: Column(
              children: List.generate(images.length, (index) {
                final isSelected = _activeImageIndex == index;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () => _goToImage(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      height: 104,
                      width: 82,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
                        border: Border.all(
                          color: isSelected
                              ? Colors.black
                              : Colors.grey.shade200,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Image.network(
                        BrandConfig.optimizedImageUrl(
                          images[index],
                          width: 220,
                        ),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        if (images.length > 1) const SizedBox(width: 16),
        Expanded(
          child: _buildProductImageCarouselFrame(height: 620, showArrows: true),
        ),
      ],
    );
  }

  Widget _buildProductImageCarouselFrame({
    required double height,
    required bool showArrows,
  }) {
    final images = widget.product.images;
    final wishlist = ref.watch(wishlistProvider);
    final bool isLiked = wishlist.contains(widget.product.id);

    return Column(
      children: [
        Container(
          height: height,
          width: double.infinity,
          color: const Color(0xFFF5F5F5),
          child: images.isEmpty
              ? const Center(
                  child: Icon(
                    Icons.photo_size_select_actual_outlined,
                    color: Colors.black12,
                    size: 40,
                  ),
                )
              : Stack(
                  children: [
                    ScrollConfiguration(
                      behavior: const _MouseDragScrollBehavior(),
                      child: PageView.builder(
                        controller: _imagePageController,
                        itemCount: images.length,
                        onPageChanged: (index) =>
                            setState(() => _activeImageIndex = index),
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.all(14),
                            child: Image.network(
                              BrandConfig.optimizedImageUrl(
                                images[index],
                                width: 1200,
                              ),
                              fit: BoxFit.contain,
                              loadingBuilder: (context, child, progress) {
                                if (progress == null) return child;
                                return const Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.5,
                                    color: Colors.black,
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                    Positioned(
                      bottom: 14,
                      left: 14,
                      child: Container(
                        color: Colors.white.withValues(alpha: 0.92),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        child: Text(
                          _activeImageIndex >= 2
                              ? 'LOOKBOOK STYLING (${_activeImageIndex + 1}/${images.length})'
                              : 'ARCHIVE SHOT (${_activeImageIndex + 1}/${images.length})',
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 9,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 14,
                      right: 14,
                      child: InkWell(
                        onTap: () => ref
                            .read(wishlistProvider.notifier)
                            .toggle(widget.product.id),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          color: Colors.white.withValues(alpha: 0.92),
                          child: Icon(
                            isLiked
                                ? Icons.favorite
                                : Icons.favorite_border_outlined,
                            color: Colors.black,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    if (showArrows && images.length > 1) ...[
                      if (_activeImageIndex > 0)
                        Positioned(
                          left: 12,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: _ArrowButton(
                              icon: Icons.chevron_left,
                              onTap: () => _goToImage(_activeImageIndex - 1),
                            ),
                          ),
                        ),
                      if (_activeImageIndex < images.length - 1)
                        Positioned(
                          right: 12,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: _ArrowButton(
                              icon: Icons.chevron_right,
                              onTap: () => _goToImage(_activeImageIndex + 1),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
        ),
        const SizedBox(height: 12),
        if (images.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(images.length, (index) {
              final bool isCurrent = _activeImageIndex == index;
              return InkWell(
                onTap: () => _goToImage(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 3,
                  width: isCurrent ? 26 : 10,
                  color: isCurrent ? Colors.black : Colors.grey.shade300,
                ),
              );
            }),
          ),
      ],
    );
  }

  Widget _buildProductSpecificationColumnPanel() {
    final product = widget.product;
    final bag = ref.watch(bagProvider);
    final bool isInBag = bag.any((p) => p.id == product.id);
    final List<MapEntry<String, String>> measurementRows =
        _buildDynamicMeasurements(product);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                product.category.toUpperCase(),
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.black45,
                  fontSize: 11,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              color: product.isSoldOut ? Colors.black : const Color(0xFFF3F3F3),
              child: Text(
                product.isSoldOut ? 'SOLD OUT' : '1 OF 1 ARCHIVE',
                style: TextStyle(
                  color: product.isSoldOut ? Colors.white : Colors.black,
                  fontSize: 9,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          product.title.toUpperCase(),
          style: const TextStyle(
            color: Colors.black,
            fontSize: 21,
            height: 1.3,
            letterSpacing: 0.8,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'CONDITION: ',
              style: TextStyle(
                color: Colors.black45,
                fontSize: 11,
                letterSpacing: 0.8,
              ),
            ),
            Expanded(
              child: Text(
                product.condition.toUpperCase(),
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'PKR ${product.price}',
              style: const TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (product.originalPrice > product.price)
              Text(
                'PKR ${product.originalPrice}',
                style: const TextStyle(
                  color: Colors.black38,
                  fontSize: 14,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Divider(color: Colors.grey.shade200),
        const SizedBox(height: 18),
        if (product.description.isNotEmpty) ...[
          const Text(
            'ARCHIVE NOTES',
            style: TextStyle(
              color: Colors.black,
              fontSize: 11,
              letterSpacing: 1.4,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            product.description,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 13,
              height: 1.65,
            ),
          ),
          const SizedBox(height: 22),
          Divider(color: Colors.grey.shade200),
          const SizedBox(height: 18),
        ],
        const Text(
          'GARMENT MEASUREMENTS (FLAT LAY)',
          style: TextStyle(
            color: Colors.black,
            fontSize: 11,
            letterSpacing: 1.4,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...measurementRows.map(
          (entry) => _buildMeasurementRowSpecDetailTile(entry.key, entry.value),
        ),
        const SizedBox(height: 22),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          color: const Color(0xFFF5F5F5),
          child: const Text(
            'PRE-LOVED ARCHIVE STANDARD: Individually sourced, steamed & verified 10/10 pristine. Never restocked.',
            style: TextStyle(fontSize: 11, color: Colors.black87, height: 1.4),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: product.isSoldOut
                ? null
                : () {
                    if (isInBag) {
                      Navigator.pop(context);
                      widget.onOpenBag?.call();
                      return;
                    }
                    final added =
                        ref.read(bagProvider.notifier).addItem(product);
                    if (added && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: Colors.black,
                          content: const Text(
                            'ADDED TO BAG — 1 OF 1 RESERVED IN SESSION',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              letterSpacing: 1.2,
                            ),
                          ),
                          action: widget.onOpenBag != null
                              ? SnackBarAction(
                                  label: 'VIEW BAG',
                                  textColor: Colors.white,
                                  onPressed: () {
                                    Navigator.pop(context);
                                    widget.onOpenBag?.call();
                                  },
                                )
                              : null,
                        ),
                      );
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  product.isSoldOut ? Colors.grey.shade300 : Colors.black,
              foregroundColor:
                  product.isSoldOut ? Colors.black54 : Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 22),
              elevation: 0,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
            ),
            child: Text(
              product.isSoldOut
                  ? 'SOLD OUT — ARCHIVED'
                  : isInBag
                      ? 'IN YOUR BAG — PROCEED TO CHECKOUT'
                      : 'ADD TO BAG — 1 AVAILABLE',
              style: const TextStyle(
                fontSize: 12,
                letterSpacing: 2,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Center(
          child: Text(
            'PKR 250 FLAT COD ACROSS PAKISTAN • FREE OVER PKR 5000',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black45,
              fontSize: 9,
              letterSpacing: 1,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ..._buildStyledWithSection(),
      ],
    );
  }

  List<Widget> _buildStyledWithSection() {
    final matchingLooks = sirrahJournalLooks
        .where((l) => l.productIds.contains(widget.product.id))
        .toList();
    if (matchingLooks.isEmpty) return [];

    final look = matchingLooks.first;
    final companionIds =
        look.productIds.where((id) => id != widget.product.id).toList();
    final catalog = ref.watch(liveCatalogStreamProvider).value ?? [];
    final companions = catalog
        .where((p) => companionIds.contains(p.id) && !p.isSoldOut)
        .toList();

    if (companions.isEmpty) return [];

    return [
      const SizedBox(height: 28),
      Divider(color: Colors.grey.shade200),
      const SizedBox(height: 16),
      Text(
        'STYLED IN ${look.number} — COMPLETE THE OUTFIT',
        style: const TextStyle(
          fontSize: 11,
          letterSpacing: 1.4,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 12),
      ...companions.map(
        (comp) => InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductDetailsScreen(
                product: comp,
                onOpenBag: widget.onOpenBag,
              ),
            ),
          ),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 58,
                  color: const Color(0xFFF5F5F5),
                  padding: const EdgeInsets.all(4),
                  child: comp.images.isNotEmpty
                      ? Image.network(
                          BrandConfig.optimizedImageUrl(
                            comp.images.first,
                            width: 200,
                          ),
                          fit: BoxFit.contain,
                        )
                      : const SizedBox(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        comp.title.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'PKR ${comp.price}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, size: 12),
              ],
            ),
          ),
        ),
      ),
    ];
  }

  List<MapEntry<String, String>> _buildDynamicMeasurements(ProductModel p) {
    final m = p.measurements;
    final List<MapEntry<String, String>> rows = [];

    if (m.chest > 0) {
      rows.add(MapEntry('CHEST (PIT TO PIT)', '${m.chest} INCHES'));
    }
    if (m.waist > 0) {
      rows.add(MapEntry('WAIST', '${m.waist} INCHES'));
    }
    if (m.hips > 0) {
      rows.add(MapEntry('HIPS (FLAT)', '${m.hips} INCHES'));
    }
    if (m.inseam > 0) {
      rows.add(MapEntry('INSEAM', '${m.inseam} INCHES'));
    }
    if (m.shoulder > 0) {
      rows.add(MapEntry('SHOULDER', '${m.shoulder} INCHES'));
    }
    if (m.sleeves > 0) {
      rows.add(MapEntry('SLEEVE LENGTH', '${m.sleeves} INCHES'));
    }
    if (m.width > 0) {
      rows.add(MapEntry('WIDTH', '${m.width} INCHES'));
    }
    if (m.length > 0) {
      rows.add(MapEntry('LENGTH', '${m.length} INCHES'));
    }

    if (rows.isEmpty) {
      rows.add(const MapEntry('FIT', 'ONE SIZE — STRETCH KNIT'));
    }
    return rows;
  }

  Widget _buildMeasurementRowSpecDetailTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 11,
                letterSpacing: 0.6,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ArrowButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          border: Border.all(color: Colors.black12),
        ),
        child: Icon(icon, color: Colors.black, size: 22),
      ),
    );
  }
}