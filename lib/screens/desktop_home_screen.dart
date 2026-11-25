import 'package:flutter/material.dart';
import '../widgets/desktop_header.dart';
import '../widgets/desktop_catalog_view.dart';

class DesktopHomeScreen extends StatefulWidget {
  const DesktopHomeScreen({super.key});

  @override
  State<DesktopHomeScreen> createState() => _DesktopHomeScreenState();
}

class _DesktopHomeScreenState extends State<DesktopHomeScreen> {
  
  String currentActiveView = 'home';
  String selectedCategory = 'all';
  bool showUserLoginModal = false; 
  
  final ScrollController _scrollController = ScrollController();
  bool _isScrolledDown = false;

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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          
          
          
          AnimatedOpacity(
            
            opacity: (currentActiveView == 'home' || currentActiveView == 'cart' || currentActiveView == 'favorites') ? 1.0 : 0.15,
            duration: const Duration(milliseconds: 250),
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
              },
              onCategoryChanged: (cat) {
                setState(() {
                  selectedCategory = cat;
                  currentActiveView = 'home'; 
                });
              },
            ),
          ),

          
          
          
          if (showUserLoginModal) _buildUserAccountOverlayModal(),
        ],
      ),
    );
  }

  
  Widget _buildActiveMainContentView() {
    switch (currentActiveView) {
      case 'cart':
        return _buildFullCheckoutCartScreenView();
      case 'favorites':
        return _buildFullUserWishlistScreenView();
      case 'home':
      default:
        return DesktopCatalogView(activeCategory: selectedCategory);
    }
  }

  
  Widget _buildFullCheckoutCartScreenView() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('YOUR SHOPPING BAG', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24, letterSpacing: 2)),
          const SizedBox(height: 40),
          
          Text('YOUR BAG IS CURRENTLY EMPTY.', style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }

  
  Widget _buildFullUserWishlistScreenView() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('YOUR FAVORITES', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24, letterSpacing: 2)),
          const SizedBox(height: 40),
          Text('YOU HAVE NOT ARCHIVED ANY ITEMS TO YOUR WISHLIST YET.', style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }

  
  Widget _buildUserAccountOverlayModal() {
    return Container(
      color: Colors.black.withOpacity(0.4),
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
                  Text('LOG IN OR JOIN', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16, letterSpacing: 1)),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.black, size: 20),
                    onPressed: () => setState(() => showUserLoginModal = false),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              const TextField(
                decoration: InputDecoration(hintText: 'Enter email address'),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {},
                  child: const Text('CONTINUE', style: TextStyle(letterSpacing: 2)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  
  Widget _buildFullscreenMenuOverlay() {
    return Positioned(
      top: _isScrolledDown ? 70 : 110,
      left: 0, right: 0, bottom: 0,
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(60),
        child: Text('FULL COLOUMN OVERLAY NAVIGATION MENU', style: Theme.of(context).textTheme.titleLarge),
      ),
    );
  }

  Widget _buildSearchOverlayPanel() {
    return Positioned(
      top: _isScrolledDown ? 70 : 110,
      left: 0, right: 0, bottom: 0,
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(60),
        child: Text('PREDICTIVE DISCOVERY SEARCH BAR OVERLAY PANEL', style: Theme.of(context).textTheme.titleLarge),
      ),
    );
  }
}
