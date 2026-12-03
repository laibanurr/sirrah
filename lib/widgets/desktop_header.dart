import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/store_provider.dart';

class DesktopHeader extends ConsumerWidget {
  final String activeView;
  final bool isScrolled;
  final ValueChanged<String> onViewChanged;
  final ValueChanged<String> onCategoryChanged;

  const DesktopHeader({
    super.key,
    required this.activeView,
    required this.isScrolled,
    required this.onCategoryChanged,
    required this.onViewChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bagCount = ref.watch(bagProvider).length;
    final wishlistCount = ref.watch(wishlistProvider).length;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          height: isScrolled ? 0 : 36,
          curve: Curves.easeInOut,
          child: Container(
            width: double.infinity,
            color: Colors.black,
            child: isScrolled
                ? const SizedBox()
                : const Center(
                    child: Text(
                      'PKR 250 NATIONWIDE COD • FREE DELIVERY OVER PKR 5000.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          margin: isScrolled
              ? EdgeInsets.zero
              : const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
          padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 18),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            boxShadow: isScrolled
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () => onViewChanged(
                        activeView == 'menu' ? 'home' : 'menu',
                      ),
                      child: Text(
                        activeView == 'menu' ? 'CLOSE' : 'MENU',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: 12,
                              letterSpacing: 1.5,
                            ),
                      ),
                    ),
                    const SizedBox(width: 24),
                    InkWell(
                      onTap: () => onViewChanged(
                        activeView == 'journal' ? 'home' : 'journal',
                      ),
                      child: Text(
                        'JOURNAL',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: 12,
                              letterSpacing: 1.5,
                              decoration: activeView == 'journal'
                                  ? TextDecoration.underline
                                  : TextDecoration.none,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => onCategoryChanged('all'),
                child: Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(
                    'SIRRAH',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: isScrolled ? 25 : 29,
                          letterSpacing: 5,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _HeaderIcon(
                      icon: Icons.person_outline,
                      onTap: () => onViewChanged('user'),
                    ),
                    const SizedBox(width: 22),
                    _HeaderIcon(
                      icon: activeView == 'search'
                          ? Icons.close
                          : Icons.search_outlined,
                      onTap: () => onViewChanged(
                        activeView == 'search' ? 'home' : 'search',
                      ),
                    ),
                    const SizedBox(width: 22),
                    _HeaderIcon(
                      icon: activeView == 'cart'
                          ? Icons.shopping_bag
                          : Icons.shopping_bag_outlined,
                      badgeCount: bagCount,
                      onTap: () => onViewChanged(
                        activeView == 'cart' ? 'home' : 'cart',
                      ),
                    ),
                    const SizedBox(width: 22),
                    _HeaderIcon(
                      icon: activeView == 'favorites'
                          ? Icons.favorite
                          : Icons.favorite_border_outlined,
                      badgeCount: wishlistCount,
                      onTap: () => onViewChanged(
                        activeView == 'favorites' ? 'home' : 'favorites',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  final IconData icon;
  final int badgeCount;
  final VoidCallback onTap;

  const _HeaderIcon({
    required this.icon,
    this.badgeCount = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(icon, color: Colors.black, size: 22),
          if (badgeCount > 0)
            Positioned(
              right: -7,
              top: -5,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                color: Colors.black,
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}