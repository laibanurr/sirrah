import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sirrah/models/product_model.dart';
import 'package:sirrah/repositories/product_repository.dart';

class FirebaseProductRepository implements ProductRepository {
  final FirebaseFirestore _firestore;
  FirebaseProductRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _productCollection =>
      _firestore.collection('products');

  @override
  Future<ProductModel> getProductById(String id) async {
    final doc = await _productCollection.doc(id).get();
    if (!doc.exists) {
      throw StateError('product $id not found in the archieve');
    }
    return ProductModel.fromFirestore(doc);
  }

  @override
  Stream<List<ProductModel>> watchLiveCatalog() {
    return _productCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ProductModel.fromFirestore(doc))
              .toList(),
        );
  }

  @override
  Stream<List<ProductModel>> watchProductByCategory(String category) {
    return _productCollection
        .where('category', isEqualTo: category)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ProductModel.fromFirestore(doc))
              .toList(),
        );
  }
}
