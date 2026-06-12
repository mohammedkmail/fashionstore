import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/product.dart';
import '../services/product_service.dart';

import '../widgets/app_logo3.dart';
import '../widgets/product_card.dart';

import 'products_page.dart';
import 'search_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: StreamBuilder<List<Product>>(
        stream: ProductService().getAllProducts(),

        builder: (context, snapshot) {

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(18),

                child: Text(
                  'Error: ${snapshot.error}',

                  textAlign:
                  TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState ==
              ConnectionState.waiting) {

            return const Center(
              child:
              CircularProgressIndicator(),
            );
          }

          final products =
              snapshot.data ?? [];

          if (products.isEmpty) {

            return const Center(
              child: Text(
                'No products found',
              ),
            );
          }

          final popular = products
              .where((p) => p.isPopular)
              .toList();

          final categories = products
              .map((p) => p.category)
              .where((c) => c.isNotEmpty)
              .toSet()
              .toList();

          return ListView(
            padding:
            const EdgeInsets.all(18),

            children: [

              // LOGO + SEARCH
              Column(
                children: [

                  Align(
                    alignment:
                    Alignment.centerLeft,

                    child: AppLogo(),
                  ),

                  const SizedBox(
                    height: 6,
                  ),

                  TextField(
                    readOnly: true,

                    onTap: () {

                      Navigator.push(
                        context,

                        MaterialPageRoute(
                          builder: (_) =>
                          const SearchPage(),
                        ),
                      );
                    },

                    decoration:
                    const InputDecoration(
                      hintText:
                      'Search products',

                      prefixIcon:
                      Icon(Icons.search),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // HERO BANNER
              Container(
                height: 210,

                padding:
                const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  borderRadius:
                  BorderRadius.circular(28),

                  image:
                  const DecorationImage(

                    image: NetworkImage(
                      'https://images.unsplash.com/photo-1516257984-b1b4d707412e?w=1200',
                    ),

                    fit: BoxFit.cover,
                    opacity: .50,
                  ),

                  gradient:
                  const LinearGradient(
                    colors: [
                      Color(0xFF181818),
                      Color(0xFF000000),
                    ],
                  ),
                ),

                child: const Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    Text(
                      'NEW COLLECTION',

                      style: TextStyle(
                        color:
                        AppColors.primary,

                        fontSize: 12,
                        letterSpacing: 2,
                      ),
                    ),

                    SizedBox(height: 8),

                    Text(
                      'Men’s\nEssentials',

                      style: TextStyle(
                        fontSize: 32,

                        fontWeight:
                        FontWeight.w900,

                        height: 1,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // CATEGORIES
              SizedBox(
                height: 92,

                child: ListView.builder(
                  scrollDirection:
                  Axis.horizontal,

                  itemCount:
                  categories.length,

                  itemBuilder:
                      (context, index) {

                    final category =
                    categories[index];

                    return Padding(
                      padding:
                      const EdgeInsets.only(
                        right: 8,
                      ),

                      child: InkWell(
                        borderRadius:
                        BorderRadius.circular(
                          20,
                        ),

                        onTap: () {

                          Navigator.push(
                            context,

                            MaterialPageRoute(
                              builder: (_) =>
                                  ProductsPage(
                                    category:
                                    category,
                                  ),
                            ),
                          );
                        },

                        child: Container(
                          width: 95,

                          decoration:
                          BoxDecoration(
                            color:
                            AppColors.surface,

                            borderRadius:
                            BorderRadius.circular(
                              20,
                            ),

                            border:
                            Border.all(
                              color:
                              AppColors.border,
                            ),
                          ),

                          child: Column(
                            mainAxisAlignment:
                            MainAxisAlignment
                                .center,

                            children: [

                              const Icon(
                                Icons
                                    .checkroom_outlined,

                                color:
                                AppColors.primary,
                              ),

                              const SizedBox(
                                height: 8,
                              ),

                              Text(
                                category,

                                maxLines: 1,

                                overflow:
                                TextOverflow
                                    .ellipsis,

                                style:
                                const TextStyle(
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 18),

              // POPULAR PICKS
              const Text(
                'Popular Picks',

                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              if (popular.isEmpty)

                const Padding(
                  padding:
                  EdgeInsets.symmetric(
                    vertical: 20,
                  ),

                  child: Text(
                    'No popular products found',
                  ),
                )

              else

                GridView.builder(
                  itemCount:
                  popular.length,

                  shrinkWrap: true,

                  physics:
                  const NeverScrollableScrollPhysics(),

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
                        popular[i],
                      ),
                ),

              const SizedBox(height: 18),

              // NEW ARRIVALS
              const Text(
                'New Arrivals',

                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              GridView.builder(
                itemCount:
                products.length,

                shrinkWrap: true,

                physics:
                const NeverScrollableScrollPhysics(),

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
                      products[i],
                    ),
              ),
            ],
          );
        },
      ),
    );
  }
}