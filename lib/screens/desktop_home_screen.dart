import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sirrah/providers/store_provider.dart';
import '../config/brand_config.dart';
import '../models/product_model.dart';
import '../providers/repo_providers/product_repo_provider.dart';
import '../screens/product_detail_screen.dart';
import '../widgets/concierge_button.dart';
import '../widgets/desktop_catalog_view.dart';
import '../widgets/desktop_header.dart';
import '../widgets/journal_view.dart';
import '../widgets/sirrah_footer.dart';

class DesktopHomeScreen extends ConsumerStatefulWidget {
  const DesktopHomeScreen({super.key});

  @override
  ConsumerState<DesktopHomeScreen> createState() => _DesktopHomeScreenState();
}

class _DesktopHomeScreenState extends ConsumerState<DesktopHomeScreen> {
  String currentActiveView = 'home';
  String selectedCategory = 'all';
  bool showUserLoginModal = false;

  final ScrollController _scrollController = ScrollController();
  bool _isScrolledDown = false;

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _emailLoginCtrl = TextEditingController();
  bool _isPlacingOrder = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.offset > 20 && !_isScrolledDown) {
        setState(() => _isScrolledDown = true);
      } else if (_scrollController.offset <= 20 && _isScrolledDown) {
        setState(() => _isScrolledDown = false);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _cityCtrl.dispose();
    _addressCtrl.dispose();
    _notesCtrl.dispose();
    _emailLoginCtrl.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    }
  }

  void _selectCategory(String category) {
    setState(() {
      selectedCategory = category;
      currentActiveView = 'home';
    });
    _scrollToTop();
  }

  void _openView(String view) {
    setState(() => currentActiveView = view);
    _scrollToTop();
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
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 120),
                  _buildActiveMainContentView(),
                ],
              ),
            ),
          ),
          if (currentActiveView == 'menu') _buildFullscreenMenuOverlay(),
          if (currentActiveView == 'search') _buildSearchOverlayPanel(),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: DesktopHeader(
              activeView: currentActiveView,
              isScrolled: _isScrolledDown,
              onViewChanged: (view) {
                setState(() {
                  if (view == 'user') {
                    showUserLoginModal = true;
                  } else {
                    currentActiveView = view;
                  }
                });
                if (view == 'journal' || view == 'cart' || view == 'favorites') {
                  _scrollToTop();
                }
              },
              onCategoryChanged: _selectCategory,
            ),
          ),
          if (!showUserLoginModal)
            Positioned(
              bottom: 24,
              right: 24,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_isScrolledDown) ...[
                    InkWell(
                      onTap: _scrollToTop,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.black12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.keyboard_arrow_up,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  const ConciergeButton(),
                ],
              ),
            ),
          if (showUserLoginModal) _buildUserAccountOverlayModal(),
        ],
      ),
    );
  }

  Widget _buildActiveMainContentView() {
    switch (currentActiveView) {
      case 'journal':
        return SirrahJournalView(
          onBackToCatalog: () => _openView('home'),
          onOpenBag: () => _openView('cart'),
        );
      case 'cart':
        return _buildFullCheckoutCartScreenView();
      case 'favorites':
        return _buildFullUserWishlistScreenView();
      case 'home':
      default:
        return DesktopCatalogView(
          activeCategory: selectedCategory,
          onCategoryChanged: _selectCategory,
          onOpenBag: () => _openView('cart'),
          onOpenVipModal: () => setState(() => showUserLoginModal = true),
          onOpenJournal: () => _openView('journal'),
        );
    }
  }

  Widget _buildFullCheckoutCartScreenView() {
    final bagItems = ref.watch(bagProvider);
    final int subtotal = bagItems.fold(0, (s, p) => s + p.price);
    final int shipping = bagItems.isEmpty
        ? 0
        : (subtotal >= BrandConfig.freeDeliveryThreshold
            ? 0
            : BrandConfig.codDeliveryFee);
    final int total = subtotal + shipping;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'YOUR SHOPPING BAG (${bagItems.length})',
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge
                        ?.copyWith(fontSize: 22, letterSpacing: 2),
                  ),
                  TextButton(
                    onPressed: () => _openView('home'),
                    child: const Text(
                      '← CONTINUE BROWSING',
                      style: TextStyle(color: Colors.black, letterSpacing: 1.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              if (bagItems.isEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YOUR BAG IS CURRENTLY EMPTY.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => _openView('home'),
                      child: const Text('EXPLORE WINTER DROP'),
                    ),
                  ],
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 6,
                      child: Column(
                        children: bagItems.map((item) {
                          return Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: Colors.grey.shade200),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 90,
                                  height: 110,
                                  color: const Color(0xFFF5F5F5),
                                  padding: const EdgeInsets.all(6),
                                  child: item.images.isNotEmpty
                                      ? Image.network(
                                          BrandConfig.optimizedImageUrl(
                                            item.images.first,
                                            width: 300,
                                          ),
                                          fit: BoxFit.contain,
                                        )
                                      : const SizedBox(),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title.toUpperCase(),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                          letterSpacing: 0.6,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '1 OF 1 ARCHIVE • ${item.condition}',
                                        style: const TextStyle(
                                          color: Colors.black45,
                                          fontSize: 11,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'PKR ${item.price}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => ref
                                      .read(bagProvider.notifier)
                                      .removeItem(item.id),
                                  icon: const Icon(Icons.close, size: 18),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(width: 56),
                    Expanded(
                      flex: 4,
                      child: Container(
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'CASH ON DELIVERY CHECKOUT',
                              style: TextStyle(
                                fontSize: 13,
                                letterSpacing: 1.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 18),
                            TextField(
                              controller: _nameCtrl,
                              decoration: const InputDecoration(
                                hintText: 'Full Name',
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _phoneCtrl,
                              decoration: const InputDecoration(
                                hintText: 'Phone / WhatsApp (e.g. 03XX-XXXXXXX)',
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _cityCtrl,
                              decoration: const InputDecoration(
                                hintText: 'City',
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _addressCtrl,
                              maxLines: 2,
                              decoration: const InputDecoration(
                                hintText: 'Complete Delivery Address',
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _notesCtrl,
                              decoration: const InputDecoration(
                                hintText: 'Courier Note (Optional)',
                              ),
                            ),
                            const SizedBox(height: 20),
                            _summaryRow('SUBTOTAL', 'PKR $subtotal'),
                            _summaryRow(
                              'DELIVERY (TCS / COD)',
                              shipping == 0 ? 'FREE' : 'PKR $shipping',
                            ),
                            const Divider(height: 24),
                            _summaryRow(
                              'TOTAL PAYABLE (COD)',
                              'PKR $total',
                              bold: true,
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _isPlacingOrder
                                    ? null
                                    : () => _submitCodOrder(bagItems),
                                child: Text(
                                  _isPlacingOrder
                                      ? 'RESERVING 1-OF-1 PIECE...'
                                      : 'CONFIRM COD ORDER',
                                  style: const TextStyle(letterSpacing: 2),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 60),
        const SirrahFooter(),
      ],
    );
  }

  Future<void> _submitCodOrder(List<ProductModel> items) async {
    if (_nameCtrl.text.trim().isEmpty ||
        _phoneCtrl.text.trim().isEmpty ||
        _cityCtrl.text.trim().isEmpty ||
        _addressCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill Name, Phone, City, and Address.'),
        ),
      );
      return;
    }

    final savedName = _nameCtrl.text.trim();
    final savedCity = _cityCtrl.text.trim();
    final int subtotal = items.fold(0, (s, p) => s + p.price);
    final int shipping = subtotal >= BrandConfig.freeDeliveryThreshold
        ? 0
        : BrandConfig.codDeliveryFee;
    final int savedTotal = subtotal + shipping;

    setState(() => _isPlacingOrder = true);
    try {
      final orderId = await placeAtomicCodOrder(
        items: items,
        fullName: _nameCtrl.text,
        phone: _phoneCtrl.text,
        city: _cityCtrl.text,
        address: _addressCtrl.text,
        notes: _notesCtrl.text,
      );
      ref.read(bagProvider.notifier).clear();
      _nameCtrl.clear();
      _phoneCtrl.clear();
      _cityCtrl.clear();
      _addressCtrl.clear();
      _notesCtrl.clear();

      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          backgroundColor: Colors.white,
          title: const Text(
            'ORDER CONFIRMED',
            style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Your 1-of-1 piece(s) are now locked exclusively for you.\n\n'
            'Order Ref: $orderId\n'
            'Payment: Cash on Delivery (PKR $savedTotal)\n\n'
            'Tap below to verify on WhatsApp for fastest dispatch.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'CLOSE',
                style: TextStyle(color: Colors.black54),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () {
                BrandConfig.openWhatsAppOrderConfirm(
                  orderId: orderId,
                  customerName: savedName,
                  city: savedCity,
                  total: savedTotal,
                );
              },
              icon: const Icon(Icons.chat_outlined, size: 15),
              label: const Text('VERIFY ON WHATSAPP'),
            ),
          ],
        ),
      );
      _openView('home');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: Colors.black, content: Text('$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isPlacingOrder = false);
    }
  }

  Widget _summaryRow(String label, String val, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              color: bold ? Colors.black : Colors.black54,
            ),
          ),
          Text(
            val,
            style: TextStyle(
              fontSize: bold ? 14 : 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFullUserWishlistScreenView() {
    final wishlistIds = ref.watch(wishlistProvider);
    final catalogAsync = ref.watch(liveCatalogStreamProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'YOUR FAVORITES (${wishlistIds.length})',
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge
                        ?.copyWith(fontSize: 22, letterSpacing: 2),
                  ),
                  TextButton(
                    onPressed: () => _openView('home'),
                    child: const Text(
                      '← BACK TO ARCHIVE',
                      style: TextStyle(color: Colors.black, letterSpacing: 1.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              catalogAsync.when(
                loading: () =>
                    const CircularProgressIndicator(color: Colors.black),
                error: (e, _) => Text('Error: $e'),
                data: (all) {
                  final saved =
                      all.where((p) => wishlistIds.contains(p.id)).toList();
                  if (saved.isEmpty) {
                    return Text(
                      'YOU HAVE NOT ARCHIVED ANY ITEMS TO YOUR WISHLIST YET.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    );
                  }
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: saved.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 30,
                      childAspectRatio: 0.72,
                    ),
                    itemBuilder: (ctx, i) {
                      final item = saved[i];
                      return InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductDetailsScreen(
                              product: item,
                              onOpenBag: () => _openView('cart'),
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Container(
                                width: double.infinity,
                                color: const Color(0xFFF5F5F5),
                                padding: const EdgeInsets.all(10),
                                child: item.images.isNotEmpty
                                    ? Image.network(
                                        BrandConfig.optimizedImageUrl(
                                          item.images.first,
                                          width: 500,
                                        ),
                                        fit: BoxFit.contain,
                                      )
                                    : const SizedBox(),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              item.title.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              item.isSoldOut ? 'SOLD OUT' : 'PKR ${item.price}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 60),
        const SirrahFooter(),
      ],
    );
  }

  Widget _buildUserAccountOverlayModal() {
    return Container(
      color: Colors.black.withValues(alpha: 0.45),
      width: double.infinity,
      height: double.infinity,
      child: Center(
        child: Container(
          color: Colors.white,
          width: 480,
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'JOIN SIRRAH VIP LIST',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 15,
                          letterSpacing: 1.5,
                        ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.black, size: 20),
                    onPressed: () =>
                        setState(() => showUserLoginModal = false),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'No account needed to check out — enter your email for early Drop 02 (Bags & Shoes) alerts.',
                style: TextStyle(color: Colors.black54, fontSize: 12),
              ),
              const SizedBox(height: 22),
              TextField(
                controller: _emailLoginCtrl,
                decoration: const InputDecoration(
                  hintText: 'Enter email address',
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    try {
                      await subscribeNewsletterEmail(_emailLoginCtrl.text);
                      _emailLoginCtrl.clear();
                      if (mounted) {
                        setState(() => showUserLoginModal = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: Colors.black,
                            content: Text('SUBSCRIBED TO SIRRAH ARCHIVE.'),
                          ),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('$e')),
                        );
                      }
                    }
                  },
                  child: const Text(
                    'CONTINUE',
                    style: TextStyle(letterSpacing: 2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFullscreenMenuOverlay() {
    final items = [
      {'label': 'SHOP ALL WINTER ARCHIVE', 'cat': 'all'},
      {'label': 'OUTERWEAR & KNITS', 'cat': 'outerwear'},
      {'label': 'BOTTOMS', 'cat': 'bottoms'},
      {'label': 'SCARVES & BEANIES', 'cat': 'accessories'},
      {'label': 'BAGS (NEXT DROP)', 'cat': 'bags'},
      {'label': 'SHOES (NEXT DROP)', 'cat': 'shoes'},
    ];

    return Positioned(
      top: _isScrolledDown ? 72 : 112,
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 50),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'COLLECTIONS',
                    style: TextStyle(
                      color: Colors.black45,
                      fontSize: 11,
                      letterSpacing: 2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ...items.map(
                    (it) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: InkWell(
                        onTap: () => _selectCategory(it['cat']!),
                        child: Text(
                          it['label']!,
                          style: const TextStyle(
                            fontSize: 21,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'QUICK ACCESS',
                    style: TextStyle(
                      color: Colors.black45,
                      fontSize: 11,
                      letterSpacing: 2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _menuAction('THE STYLING JOURNAL', () => _openView('journal')),
                  _menuAction('WISHLIST', () => _openView('favorites')),
                  _menuAction('SHOPPING BAG', () => _openView('cart')),
                  _menuAction('VIP DROP ALERTS', () {
                    setState(() {
                      currentActiveView = 'home';
                      showUserLoginModal = true;
                    });
                  }),
                  _menuAction('WHATSAPP CONCIERGE', () {
                    BrandConfig.openWhatsAppGeneral();
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuAction(String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: InkWell(
        onTap: onTap,
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            letterSpacing: 1.5,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchOverlayPanel() {
    final query = ref.watch(searchQueryProvider).toLowerCase().trim();
    final catalogAsync = ref.watch(liveCatalogStreamProvider);

    return Positioned(
      top: _isScrolledDown ? 72 : 112,
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              autofocus: true,
              onChanged: (val) =>
                  ref.read(searchQueryProvider.notifier).setQuery(val),
              decoration: const InputDecoration(
                hintText: 'Search Zara, Cole Buxton, Knitwear, Bomber, Scarf...',
                prefixIcon: Icon(Icons.search, color: Colors.black),
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: catalogAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: Colors.black),
                ),
                error: (e, _) => Text('Error: $e'),
                data: (products) {
                  final matches = query.isEmpty
                      ? products.take(8).toList()
                      : products
                          .where(
                            (p) =>
                                p.title.toLowerCase().contains(query) ||
                                p.description.toLowerCase().contains(query) ||
                                p.category.toLowerCase().contains(query),
                          )
                          .toList();

                  if (matches.isEmpty) {
                    return const Text('NO MATCHING ARCHIVE PIECES.');
                  }

                  return GridView.builder(
                    itemCount: matches.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 24,
                      childAspectRatio: 0.72,
                    ),
                    itemBuilder: (ctx, i) {
                      final item = matches[i];
                      return InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductDetailsScreen(
                              product: item,
                              onOpenBag: () => _openView('cart'),
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Container(
                                width: double.infinity,
                                color: const Color(0xFFF5F5F5),
                                padding: const EdgeInsets.all(10),
                                child: item.images.isNotEmpty
                                    ? Image.network(
                                        BrandConfig.optimizedImageUrl(
                                          item.images.first,
                                          width: 500,
                                        ),
                                        fit: BoxFit.contain,
                                      )
                                    : const SizedBox(),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item.title.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              item.isSoldOut ? 'SOLD OUT' : 'PKR ${item.price}',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ],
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
    );
  }
}