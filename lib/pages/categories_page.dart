import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/theme/app_colors.dart';
import 'products_page.dart';
import 'search_page.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  Stream<QuerySnapshot> getProducts() {
    return FirebaseFirestore.instance.collection('products').snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: getProducts(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final docs = snapshot.data!.docs;

          final categories = docs
              .map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return data['category'] ?? '';
          })
              .where((category) => category.toString().isNotEmpty)
              .toSet()
              .toList();

          if (categories.isEmpty) {
            return const Center(
              child: Text('No categories found'),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              TextField(
                readOnly: true,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SearchPage(),
                    ),
                  );
                },
                decoration: const InputDecoration(
                  hintText: 'Search products',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 18),
              GridView.builder(
                itemCount: categories.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 1,
                ),
                itemBuilder: (_, i) {
                  final category = categories[i];

                  final count = docs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return data['category'] == category;
                  }).length;

                  final firstProduct = docs.firstWhere((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return data['category'] == category;
                  });

                  final firstData =
                  firstProduct.data() as Map<String, dynamic>;

                  final image = firstData['image'] ?? '';

                  return InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductsPage(
                          category: category,
                        ),
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        image: image.toString().isNotEmpty
                            ? DecorationImage(
                          image: NetworkImage(image),
                          fit: BoxFit.cover,
                          opacity: .5,
                        )
                            : null,
                        border: Border.all(
                          color: AppColors.border,
                        ),
                      ),
                      padding: const EdgeInsets.all(14),
                      alignment: Alignment.bottomLeft,
                      child: Text(
                        '$category\n($count)',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}