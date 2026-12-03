import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:sirrah/config/brand_config.dart';
import 'package:sirrah/models/product_model.dart';

class BagNotifier extends Notifier<List<ProductModel>> {
  @override
  List<ProductModel> build() => [];

  bool addItem(ProductModel product) {
    if (product.isSoldOut || product.isComingSoon) return false;
    if (state.any((item) => item.id == product.id)) return false;
    state = [...state, product];
    return true;
  }

  void removeItem(String productId) {
    state = state.where((item) => item.id != productId).toList();
  }

  void clear() {
    state = [];
  }
}

final bagProvider = NotifierProvider<BagNotifier, List<ProductModel>>(
  BagNotifier.new,
);

class WishlistNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  void toggle(String productId) {
    if (state.contains(productId)) {
      state = {...state}..remove(productId);
    } else {
      state = {...state, productId};
    }
  }
}

final wishlistProvider = NotifierProvider<WishlistNotifier, Set<String>>(
  WishlistNotifier.new,
);

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

/// Places an atomic 1-of-1 COD order + sends an instant Gmail alert via Web3Forms.
Future<String> placeAtomicCodOrder({
  required List<ProductModel> items,
  required String fullName,
  required String phone,
  required String city,
  required String address,
  String notes = '',
}) async {
  if (items.isEmpty) {
    throw StateError('Your bag is empty.');
  }

  final firestore = FirebaseFirestore.instance;
  final int subtotal = items.fold(0, (sum, item) => sum + item.price);
  final int deliveryFee = subtotal >= BrandConfig.freeDeliveryThreshold
      ? 0
      : BrandConfig.codDeliveryFee;
  final int total = subtotal + deliveryFee;

  final orderRef = firestore.collection('orders').doc();

  await firestore.runTransaction((transaction) async {
    for (final item in items) {
      final productRef = firestore.collection('products').doc(item.id);
      final snap = await transaction.get(productRef);

      if (!snap.exists) {
        throw StateError('${item.title} is no longer in the archive.');
      }
      final data = snap.data()!;
      if (data['isSoldOut'] == true) {
        throw StateError(
          'Too late — "${item.title}" was just claimed by another buyer.',
        );
      }
    }

    for (final item in items) {
      final productRef = firestore.collection('products').doc(item.id);
      transaction.update(productRef, {'isSoldOut': true});
    }

    transaction.set(orderRef, {
      'orderId': orderRef.id,
      'customerName': fullName.trim(),
      'phone': phone.trim(),
      'city': city.trim(),
      'address': address.trim(),
      'notes': notes.trim(),
      'paymentMethod': 'COD',
      'status': 'pending_confirmation',
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'total': total,
      'itemIds': items.map((e) => e.id).toList(),
      'items': items
          .map(
            (e) => {
              'id': e.id,
              'title': e.title,
              'price': e.price,
              'image': e.images.isNotEmpty ? e.images.first : '',
            },
          )
          .toList(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  });

  // Send instant email alert to SIRRAH Gmail (non-blocking)
  if (!BrandConfig.web3FormsAccessKey.startsWith('PASTE_')) {
    try {
      final itemLines = items
          .map((e) => '• ${e.title} (PKR ${e.price}) [${e.id}]')
          .join('\n');

      await http.post(
        Uri.parse('https://api.web3forms.com/submit'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'access_key': BrandConfig.web3FormsAccessKey,
          'subject': 'NEW SIRRAH COD ORDER (${orderRef.id}) — PKR $total',
          'from_name': 'SIRRAH Storefront',
          'order_ref': orderRef.id,
          'customer_name': fullName.trim(),
          'phone': phone.trim(),
          'city': city.trim(),
          'address': address.trim(),
          'notes': notes.trim().isEmpty ? 'None' : notes.trim(),
          'items': itemLines,
          'subtotal': 'PKR $subtotal',
          'delivery': deliveryFee == 0 ? 'FREE' : 'PKR $deliveryFee',
          'total_cod': 'PKR $total',
        }),
      );
    } catch (_) {
      // Never block an order if the email notification fails
    }
  }

  return orderRef.id;
}

Future<void> subscribeNewsletterEmail(String email) async {
  final clean = email.trim().toLowerCase();
  if (clean.isEmpty || !clean.contains('@')) {
    throw StateError('Please enter a valid email address.');
  }
  await FirebaseFirestore.instance
      .collection('newsletter_subscribers')
      .doc(clean)
      .set({
        'email': clean,
        'subscribedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
}
