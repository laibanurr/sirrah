import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import 'product_repository.dart';

class FirebaseProductRepository implements ProductRepository {
  final FirebaseFirestore _firestore;

  FirebaseProductRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _productCollection =>
      _firestore.collection('products');

  
  static const List<String> _heroPriorityIds = [
    'sirrah_004', 
    'sirrah_037', 
    'sirrah_045', 
    'sirrah_030', 
    'sirrah_018', 
    'sirrah_017', 
    'sirrah_019', 
    'sirrah_014', 
    'sirrah_001', 
    'sirrah_002', 
    'sirrah_008', 
    'sirrah_010', 
  ];

  List<ProductModel> _sortCurated(List<ProductModel> items) {
    int categoryWeight(String cat) {
      switch (cat.toLowerCase()) {
        case 'outerwear':
          return 0;
        case 'bottoms':
          return 1;
        case 'accessories':
          return 2;
        default:
          return 3;
      }
    }

    final sorted = [...items];
    sorted.sort((a, b) {
      
      if (a.isSoldOut != b.isSoldOut) return a.isSoldOut ? 1 : -1;

      
      final idxA = _heroPriorityIds.indexOf(a.id);
      final idxB = _heroPriorityIds.indexOf(b.id);
      if (idxA != -1 && idxB != -1) return idxA.compareTo(idxB);
      if (idxA != -1) return -1;
      if (idxB != -1) return 1;

      
      final catCompare =
          categoryWeight(a.category).compareTo(categoryWeight(b.category));
      if (catCompare != 0) return catCompare;

      
      return a.id.compareTo(b.id);
    });
    return sorted;
  }

  @override
  Future<ProductModel> getProductById(String id) async {
    final doc = await _productCollection.doc(id).get();
    if (!doc.exists || doc.data() == null) {
      throw StateError('product $id not found in the archive');
    }
    return ProductModel.fromFirestore(doc.data()!, doc.id);
  }

  @override
  Stream<List<ProductModel>> watchLiveCatalog() {
    return _productCollection.snapshots().map(
          (snapshot) => _sortCurated(
            snapshot.docs
                .map((doc) => ProductModel.fromFirestore(doc.data(), doc.id))
                .toList(),
          ),
        );
  }

  @override
  Stream<List<ProductModel>> watchProductByCategory(String category) {
    return _productCollection
        .where('category', isEqualTo: category)
        .snapshots()
        .map(
          (snapshot) => _sortCurated(
            snapshot.docs
                .map((doc) => ProductModel.fromFirestore(doc.data(), doc.id))
                .toList(),
          ),
        );
  }
}