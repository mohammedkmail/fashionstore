import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/product_service.dart';
import '../widgets/product_card.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() =>
      _SearchPageState();
}

class _SearchPageState
    extends State<SearchPage> {

  String query = '';

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
      ),

      body: Column(
        children: [

          Padding(
            padding:
            const EdgeInsets.all(18),

            child: TextField(
              autofocus: true,

              onChanged: (value) {
                setState(() {
                  query =
                      value.toLowerCase();
                });
              },

              decoration:
              const InputDecoration(
                hintText:
                'Search product, category...',

                prefixIcon:
                Icon(Icons.search),
              ),
            ),
          ),

          Expanded(
            child:
            StreamBuilder<List<Product>>(

              stream:
              ProductService()
                  .getAllProducts(),

              builder:
                  (context, snapshot) {

                if (!snapshot.hasData) {
                  return const Center(
                    child:
                    CircularProgressIndicator(),
                  );
                }

                final products =
                snapshot.data!;

                final results =
                products.where((p) {

                  return p.name
                      .toLowerCase()
                      .contains(query)

                      ||

                      p.category
                          .toLowerCase()
                          .contains(query);

                }).toList();

                if (results.isEmpty) {
                  return const Center(
                    child: Text(
                      'No products found',
                    ),
                  );
                }

                return GridView.builder(
                  padding:
                  const EdgeInsets.all(18),

                  itemCount:
                  results.length,

                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: .66,
                  ),

                  itemBuilder: (_, i) =>
                      ProductCard(
                        product:
                        results[i],
                      ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}