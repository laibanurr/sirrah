import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sirrah/providers/store_provider.dart';

class MobileHeader extends ConsumerWidget {
  final String activeView;
  final ValueChanged<String> onViewChanged;
  final VoidCallback? onLogoTap;

  const MobileHeader({
    super.key,
    required this.activeView,
    required this.onViewChanged,
    this.onLogoTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bagCount = ref.watch(bagProvider).length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: () =>
                  onViewChanged(activeView == 'menu' ? 'home' : 'menu'),
              child: Text(
                activeView == 'menu' ? 'CLOSE' : 'MENU',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 11,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ),
          InkWell(
            onTap: onLogoTap ?? () => onViewChanged('home'),
            child: Padding(
              padding: const EdgeInsets.only(left: 3),
              child: Text(
                'SIRRAH',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: 20,
                      letterSpacing: 3,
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
                InkWell(
                  onTap: () => onViewChanged(
                    activeView == 'search' ? 'home' : 'search',
                  ),
                  child: Icon(
                    activeView == 'search'
                        ? Icons.close
                        : Icons.search_outlined,
                    color: Colors.black,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                InkWell(
                  onTap: () => onViewChanged(
                    activeView == 'favorites' ? 'home' : 'favorites',
                  ),
                  child: Icon(
                    activeView == 'favorites'
                        ? Icons.favorite
                        : Icons.favorite_border_outlined,
                    color: Colors.black,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                InkWell(
                  onTap: () => onViewChanged(
                    activeView == 'cart' ? 'home' : 'cart',
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(
                        Icons.shopping_bag_outlined,
                        color: Colors.black,
                        size: 20,
                      ),
                      if (bagCount > 0)
                        Positioned(
                          right: -6,
                          top: -4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            color: Colors.black,
                            child: Text(
                              '$bagCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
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