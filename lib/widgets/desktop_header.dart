import 'package:flutter/material.dart';

class DesktopHeader extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          height: isScrolled ? 0 : 38,
          curve: Curves.easeInOut,
          child: Container(
            width: double.infinity,
            color: Colors.black,
            child: isScrolled
                ? const SizedBox()
                : const Center(
                    child: Text(
                      'FREE DELIVERY ON ALL ARTIFACTS OVER PKR 5000.',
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
          duration: Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          margin: isScrolled
              ? EdgeInsets.zero
              : const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            boxShadow: isScrolled
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () =>
                    onViewChanged(activeView == 'menu' ? 'home' : 'menu'),
                child: Text(
                  activeView == 'menu' ? 'CLOSE' : 'MENU',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontSize: 12, letterSpacing: 1.5),
                ),
              ),
              InkWell(
                onTap: () => onCategoryChanged('all'),
                child: Text(
                  'SIRRAH',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontSize: isScrolled ? 28 : 34,
                    letterSpacing: 8,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    color: Colors.black,
                    size: 22,
                  ),
                  const SizedBox(width: 25),

                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => onViewChanged(
                      activeView == 'search' ? 'home' : 'search',
                    ),
                    icon: Icon(
                      activeView == 'search'
                          ? Icons.close
                          : Icons.search_outlined,
                      color: Colors.black,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 25),
                  const Icon(
                    Icons.shopping_bag_outlined,
                    color: Colors.black,
                    size: 22,
                  ),
                  const SizedBox(width: 25),
                  const Icon(
                    Icons.favorite_border_outlined,
                    color: Colors.black,
                    size: 22,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
