import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sirrah/providers/store_provider.dart';
import '../config/brand_config.dart';
import '../models/product_model.dart';
import '../providers/repo_providers/product_repo_provider.dart';
import '../screens/product_detail_screen.dart';
import '../widgets/concierge_button.dart';
import '../widgets/journal_view.dart';
import '../widgets/mobile_catalog_view.dart';
import '../widgets/mobile_category_bar.dart';
import '../widgets/mobile_header.dart';
import '../widgets/sirrah_footer.dart';

class MobileHomeScreen extends ConsumerStatefulWidget {
  const MobileHomeScreen({super.key});

  @override
  ConsumerState<MobileHomeScreen> createState() => _MobileHomeScreenState();
}

class _MobileHomeScreenState extends ConsumerState<MobileHomeScreen> {
  String currentActiveView = 'home';
  String selectedCategory = 'all';

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  bool _placingOrder = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _cityCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          AnimatedOpacity(
            opacity: (currentActiveView == 'home' ||
                    currentActiveView == 'cart' ||
                    currentActiveView == 'favorites' ||
                    currentActiveView == 'journal')
                ? 1.0
                : 0.15,
            duration: const Duration(milliseconds: 200),
            child: SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: currentActiveView == 'home' ? 105 : 60),
                    _buildActiveMobileContentView(),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              color: Colors.white,
              child: SafeArea(
                bottom: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MobileHeader(
                      activeView: currentActiveView,
                      onLogoTap: () => setState(() {
                        selectedCategory = 'all';
                        currentActiveView = 'home';
                      }),
                      onViewChanged: (view) =>
                          setState(() => currentActiveView = view),
                    ),
                    if (currentActiveView == 'home')
                      MobileCategoryBar(
                        selectedCategory: selectedCategory,
                        onCategoryChanged: (cat) {
                          setState(() {
                            if (cat == 'journal') {
                              currentActiveView = 'journal';
                            } else {
                              selectedCategory = cat;
                              currentActiveView = 'home';
                            }
                          });
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (currentActiveView == 'menu') _buildMobileMenuOverlayPanel(),
          if (currentActiveView == 'search') _buildMobileSearchOverlayPanel(),
          if (currentActiveView == 'home' || currentActiveView == 'journal')
            const Positioned(
              bottom: 16,
              right: 16,
              child: ConciergeButton(compact: true),
            ),
        ],
      ),
    );
  }

  Widget _buildActiveMobileContentView() {
    switch (currentActiveView) {
      case 'journal':
        return SirrahJournalView(
          onBackToCatalog: () => setState(() => currentActiveView = 'home'),
          onOpenBag: () => setState(() => currentActiveView = 'cart'),
        );
      case 'cart':
        return _buildMobileCartView();
      case 'favorites':
        return _buildMobileFavoritesView();
      case 'home':
      default:
        return MobileCatalogView(
          activeCategory: selectedCategory,
          onCategoryChanged: (cat) => setState(() => selectedCategory = cat),
          onOpenBag: () => setState(() => currentActiveView = 'cart'),
          onOpenJournal: () => setState(() => currentActiveView = 'journal'),
        );
    }
  }

  Widget _buildMobileCartView() {
    final items = ref.watch(bagProvider);
    final subtotal = items.fold(0, (s, p) => s + p.price);
    final delivery = items.isEmpty
        ? 0
        : (subtotal >= BrandConfig.freeDeliveryThreshold
            ? 0
            : BrandConfig.codDeliveryFee);
    final total = subtotal + delivery;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'YOUR BAG (${items.length})',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: 18,
                          letterSpacing: 1.5,
                        ),
                  ),
                  TextButton(
                    onPressed: () =>
                        setState(() => currentActiveView = 'home'),
                    child: const Text(
                      '← SHOP',
                      style: TextStyle(color: Colors.black, fontSize: 11),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (items.isEmpty)
                const Text('YOUR BAG IS EMPTY.')
              else ...[
                ...items.map(
                  (item) => Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.grey.shade200),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 66,
                          height: 82,
                          color: const Color(0xFFF5F5F5),
                          padding: const EdgeInsets.all(4),
                          child: item.images.isNotEmpty
                              ? Image.network(
                                  BrandConfig.optimizedImageUrl(
                                    item.images.first,
                                    width: 260,
                                  ),
                                  fit: BoxFit.contain,
                                )
                              : const SizedBox(),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title.toUpperCase(),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'PKR ${item.price}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => ref
                              .read(bagProvider.notifier)
                              .removeItem(item.id),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'CASH ON DELIVERY DETAILS',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(hintText: 'Full Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _phoneCtrl,
                  decoration: const InputDecoration(
                    hintText: 'WhatsApp / Phone',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _cityCtrl,
                  decoration: const InputDecoration(hintText: 'City'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _addressCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(hintText: 'Full Address'),
                ),
                const SizedBox(height: 16),
                Text(
                  'TOTAL (COD): PKR $total ${delivery == 0 ? "(FREE DELIVERY)" : "(INCL. PKR $delivery DELIVERY)"}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed:
                        _placingOrder ? null : () => _placeMobileOrder(items),
                    child: Text(
                      _placingOrder ? 'RESERVING...' : 'CONFIRM COD ORDER',
                      style: const TextStyle(fontSize: 11, letterSpacing: 1.8),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 40),
        const SirrahFooter(),
      ],
    );
  }

  Future<void> _placeMobileOrder(List<ProductModel> items) async {
    if (_nameCtrl.text.trim().isEmpty ||
        _phoneCtrl.text.trim().isEmpty ||
        _cityCtrl.text.trim().isEmpty ||
        _addressCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all delivery fields.')),
      );
      return;
    }

    final savedName = _nameCtrl.text.trim();
    final savedCity = _cityCtrl.text.trim();
    final subtotal = items.fold(0, (s, p) => s + p.price);
    final delivery = subtotal >= BrandConfig.freeDeliveryThreshold
        ? 0
        : BrandConfig.codDeliveryFee;
    final savedTotal = subtotal + delivery;

    setState(() => _placingOrder = true);
    try {
      final orderId = await placeAtomicCodOrder(
        items: items,
        fullName: _nameCtrl.text,
        phone: _phoneCtrl.text,
        city: _cityCtrl.text,
        address: _addressCtrl.text,
      );
      ref.read(bagProvider.notifier).clear();
      _nameCtrl.clear();
      _phoneCtrl.clear();
      _cityCtrl.clear();
      _addressCtrl.clear();

      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          backgroundColor: Colors.white,
          title: const Text(
            'ORDER CONFIRMED',
            style: TextStyle(letterSpacing: 1.5, fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Your 1-of-1 piece(s) are locked for you.\n\n'
            'Ref: $orderId\nTotal (COD): PKR $savedTotal',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'CLOSE',
                style: TextStyle(color: Colors.black54),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                BrandConfig.openWhatsAppOrderConfirm(
                  orderId: orderId,
                  customerName: savedName,
                  city: savedCity,
                  total: savedTotal,
                );
              },
              child: const Text('VERIFY ON WHATSAPP'),
            ),
          ],
        ),
      );
      setState(() => currentActiveView = 'home');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _placingOrder = false);
    }
  }

  Widget _buildMobileFavoritesView() {
    final ids = ref.watch(wishlistProvider);
    final catalog = ref.watch(liveCatalogStreamProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'WISHLIST (${ids.length})',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: 18,
                          letterSpacing: 1.5,
                        ),
                  ),
                  TextButton(
                    onPressed: () =>
                        setState(() => currentActiveView = 'home'),
                    child: const Text(
                      '← SHOP',
                      style: TextStyle(color: Colors.black, fontSize: 11),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              catalog.when(
                loading: () =>
                    const CircularProgressIndicator(color: Colors.black),
                error: (e, _) => Text('$e'),
                data: (all) {
                  final saved =
                      all.where((p) => ids.contains(p.id)).toList();
                  if (saved.isEmpty) return const Text('NO SAVED PIECES YET.');
                  return Column(
                    children: saved
                        .map(
                          (p) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: p.images.isNotEmpty
                                ? Image.network(
                                    BrandConfig.optimizedImageUrl(
                                      p.images.first,
                                      width: 200,
                                    ),
                                    width: 48,
                                  )
                                : null,
                            title: Text(
                              p.title.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text('PKR ${p.price}'),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ProductDetailsScreen(
                                  product: p,
                                  onOpenBag: () => setState(
                                      () => currentActiveView = 'cart'),
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),
        const SirrahFooter(),
      ],
    );
  }

  Widget _buildMobileMenuOverlayPanel() {
    return Positioned(
      top: 55,
      left: 0,
      right: 0,
      bottom: 0,
      child: SafeArea(
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 34),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _mobileMenuLink('THE STYLING JOURNAL', () {
                  setState(() => currentActiveView = 'journal');
                }),
                _mobileMenuLink('SHOP ALL COLLECTION', () {
                  setState(() {
                    selectedCategory = 'all';
                    currentActiveView = 'home';
                  });
                }),
                _mobileMenuLink('OUTERWEAR & KNITS', () {
                  setState(() {
                    selectedCategory = 'outerwear';
                    currentActiveView = 'home';
                  });
                }),
                _mobileMenuLink('BOTTOMS', () {
                  setState(() {
                    selectedCategory = 'bottoms';
                    currentActiveView = 'home';
                  });
                }),
                _mobileMenuLink('SCARVES & BEANIES', () {
                  setState(() {
                    selectedCategory = 'accessories';
                    currentActiveView = 'home';
                  });
                }),
                _mobileMenuLink('BAGS (NEXT DROP)', () {
                  setState(() {
                    selectedCategory = 'bags';
                    currentActiveView = 'home';
                  });
                }),
                _mobileMenuLink('SHOES (NEXT DROP)', () {
                  setState(() {
                    selectedCategory = 'shoes';
                    currentActiveView = 'home';
                  });
                }),
                _mobileMenuLink('WISHLIST', () {
                  setState(() => currentActiveView = 'favorites');
                }),
                _mobileMenuLink('SHOPPING BAG', () {
                  setState(() => currentActiveView = 'cart');
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _mobileMenuLink(String title, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 14,
                letterSpacing: 1.5,
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
    );
  }

  Widget _buildMobileSearchOverlayPanel() {
    final query = ref.watch(searchQueryProvider).toLowerCase().trim();
    final catalog = ref.watch(liveCatalogStreamProvider);

    return Positioned(
      top: 55,
      left: 0,
      right: 0,
      bottom: 0,
      child: SafeArea(
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                autofocus: true,
                onChanged: (v) =>
                    ref.read(searchQueryProvider.notifier).setQuery(v),
                decoration: const InputDecoration(
                  hintText: 'Search Zara, Sweater, Scarf...',
                  prefixIcon: Icon(Icons.search, color: Colors.black, size: 18),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: catalog.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: Colors.black),
                  ),
                  error: (e, _) => Text('$e'),
                  data: (products) {
                    final matches = query.isEmpty
                        ? products.take(6).toList()
                        : products
                            .where(
                              (p) =>
                                  p.title.toLowerCase().contains(query) ||
                                  p.category.toLowerCase().contains(query),
                            )
                            .toList();
                    return ListView.builder(
                      itemCount: matches.length,
                      itemBuilder: (ctx, i) {
                        final item = matches[i];
                        return ListTile(
                          leading: item.images.isNotEmpty
                              ? Image.network(
                                  BrandConfig.optimizedImageUrl(
                                    item.images.first,
                                    width: 200,
                                  ),
                                  width: 44,
                                )
                              : null,
                          title: Text(
                            item.title.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text('PKR ${item.price}'),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductDetailsScreen(
                                product: item,
                                onOpenBag: () =>
                                    setState(() => currentActiveView = 'cart'),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}