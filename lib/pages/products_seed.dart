import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> uploadFashionProducts() async {
  final products = [
    // المنتجات هون
  ];

  final collection = FirebaseFirestore.instance.collection('products');

  for (final product in products) {
    await collection.add(product);
  }

  print("Products uploaded");
}