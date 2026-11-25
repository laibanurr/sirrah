import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sirrah/models/product_model.dart';
import 'package:sirrah/repositories/firebase_impl_product_repository.dart';
import 'package:sirrah/repositories/product_repository.dart';

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return FirebaseProductRepository(firestore: firestore);
});

final liveCatalogStreamProvider =
    StreamProvider.autoDispose<List<ProductModel>>((ref) {
      final repository = ref.watch(productRepositoryProvider);
      return repository.watchLiveCatalog();
    });

final productByCategoryStreamProvider = StreamProvider.autoDispose
    .family<List<ProductModel>, String>((ref, category) {
      final repository = ref.watch(productRepositoryProvider);
      return repository.watchProductByCategory(category);
    });
