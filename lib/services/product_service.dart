import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/product.dart';

class ProductService {
  final CollectionReference products =
  FirebaseFirestore.instance.collection('products');

  // ALL PRODUCTS
  Stream<List<Product>> getAllProducts() {
    return products.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;

        return Product.fromFirestore(
          data,
          doc.id,
        );
      }).toList();
    });
  }

  // PRODUCTS BY CATEGORY
  Stream<List<Product>> getProductsByCategory(
      String category,
      ) {
    return products
        .where(
      'category',
      isEqualTo: category,
    )
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;

        return Product.fromFirestore(
          data,
          doc.id,
        );
      }).toList();
    });
  }

  // ADD PRODUCT
  Future<void> addProduct(Product product) async {
    await products.add(
      product.toFirestore(),
    );
  }

  // UPDATE PRODUCT
  Future<void> updateProduct(Product product) async {
    await products
        .doc(product.docId)
        .update(
      product.toFirestore(),
    );
  }

  // DELETE PRODUCT
  Future<void> deleteProduct(String docId) async {
    await products.doc(docId).delete();
  }
}