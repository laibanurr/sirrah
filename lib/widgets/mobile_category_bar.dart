import 'package:flutter/material.dart';

class MobileCategoryBar extends StatelessWidget {
  final String selectedCategory;
  final ValueChanged<String> onCategoryChanged;

  final List<Map<String, String>> categories = const [
    {'title': 'ALL ARCHIVE', 'key': 'all'},
    {'title': 'JOURNAL', 'key': 'journal'},
    {'title': 'OUTERWEAR', 'key': 'outerwear'},
    {'title': 'BOTTOMS', 'key': 'bottoms'},
    {'title': 'ACCESSORIES', 'key': 'accessories'},
    {'title': 'BAGS', 'key': 'bags'},
    {'title': 'SHOES', 'key': 'shoes'},
  ];

  const MobileCategoryBar({
    super.key,
    required this.selectedCategory,
    required this.onCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final cat = categories[index];
          final bool isActive = selectedCategory == cat['key'];

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: InkWell(
              onTap: () => onCategoryChanged(cat['key']!),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isActive ? Colors.black : Colors.white,
                  border: Border.all(
                    color: isActive ? Colors.black : Colors.grey.shade300,
                  ),
                  borderRadius: BorderRadius.zero,
                ),
                child: Text(
                  cat['title']!,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                    color: isActive ? Colors.white : Colors.black54,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}