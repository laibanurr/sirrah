import 'package:sirrah/models/product_model.dart';

abstract class ProductRepository {
  Stream<List<ProductModel>> watchLiveCatalog();
  Stream<List<ProductModel>> watchProductByCategory(String category);
  Future<ProductModel> getProductById(String id);
}
 