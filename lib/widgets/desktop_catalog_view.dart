import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sirrah/providers/repo_providers/product_repo_provider.dart';
import '../models/product_model.dart';

class DesktopCatalogView extends ConsumerWidget {
  final String activeCategory;

  const DesktopCatalogView({
    super.key,
    required this.activeCategory,
  });

  @override
  Widget build(BuildContext context , WidgetRef ref) {
    
    final catalogAsync = activeCategory == 'all'
        ? ref.watch(liveCatalogStreamProvider)
        : ref.watch(productByCategoryStreamProvider(activeCategory));

    return catalogAsync.when(
      loading: () => const SizedBox(
        height: 400,
        child: Center(child: CircularProgressIndicator(color: Colors.black)),
      ),
      error: (err, stack) => SizedBox(
        height: 400,
        child: Center(child: Text('DATABASE CONNECTION FAILURE: $err')),
      ),
      data: (products) {
        if (products.isEmpty) {
          return const SizedBox(
            height: 400,
            child: Center(child: Text('NO ARCHIVE ARTIFACTS IN THIS BUCKET')),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 550,
              decoration: const BoxDecoration(
                color: Color(0xFFF7F7F7),
                image: DecorationImage(
                  image: NetworkImage('https://unsplash.com'),
                  fit: BoxFit.cover,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'THE WINTER DROP — DROP 01',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24, letterSpacing: 2),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Some archival garments are too clean to pass away. Explore our curated selection of 1-of-1 artifacts built for structural longevity.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.black87, fontSize: 14),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {},
                    child: const Text('SHOP CULT FAVORITES', style: TextStyle(fontSize: 12, letterSpacing: 2)),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: products.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 40,
                  childAspectRatio: 0.68, 
                ),
                itemBuilder: (context, index) {
                  final product = products[index];
                  return _buildProductCard(context, product);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProductCard(BuildContext context, ProductModel product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                color: const Color(0xFFF7F7F7),
                child: product.images.isNotEmpty
                    ? Image.network(product.images.first, fit: BoxFit.cover)
                    : const Center(child: Icon(Icons.photo_size_select_actual_outlined, color: Colors.black12)),
              ),
              Positioned(
                top: 15,
                left: 15,
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: Row(
                    children: [
                      const Icon(Icons.shopping_bag_outlined, size: 12, color: Colors.black),
                      const SizedBox(width: 5),
                      Text(
                        'QUICKSHOP',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 9, letterSpacing: 1),
                      ),
                    ],
                  ),
                ),
              ),
              const Positioned(
                top: 15,
                right: 15,
                child: Icon(Icons.favorite_border_outlined, color: Colors.black, size: 20),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        
        Text(
          product.title.toUpperCase(),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 13, letterSpacing: 1),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          'CONDITION: ${product.condition}', 
          style: const TextStyle(color: Colors.black45, fontSize: 10, letterSpacing: 1, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          'PKR ${product.price}',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700, fontSize: 13),
        ),
      ],
    );
  }
}
