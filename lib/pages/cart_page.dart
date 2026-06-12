import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/theme/app_colors.dart';
import 'checkout_page.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  double getSubtotal(List<QueryDocumentSnapshot> cartItems) {
    return cartItems.fold(0.0, (sum, doc) {
      final data = doc.data() as Map<String, dynamic>;

      final price = (data['price'] ?? 0).toDouble();
      final quantity = data['quantity'] ?? 1;

      return sum + price * quantity;
    });
  }

  @override
  Widget build(BuildContext context) {
    const shipping = 5.0;

    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login first'),
        ),
      );
    }

    final cartRef = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('cart');

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),

        actions: [
          TextButton(
            onPressed: () async {

              final items = await cartRef.get();

              for (final doc in items.docs) {
                await doc.reference.delete();
              }
            },

            child: const Text('Clear'),
          ),
        ],
      ),

      body: StreamBuilder<QuerySnapshot>(

        stream: cartRef.snapshots(),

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

          final cartItems = snapshot.data!.docs;

          if (cartItems.isEmpty) {
            return const Center(
              child: Text(
                'Your cart is empty',
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          final subtotal = getSubtotal(cartItems);
          final total = subtotal + shipping;

          return ListView(
            padding: const EdgeInsets.all(18),

            children: [

              // CART ITEMS
              ...List.generate(cartItems.length, (index) {

                final doc = cartItems[index];

                final item = doc.data() as Map<String, dynamic>;

                final name = item['name'] ?? '';
                final image = item['image'] ?? '';
                final size = item['size'] ?? '';
                final color = item['color'] ?? '';
                final price = (item['price'] ?? 0).toDouble();
                final quantity = item['quantity'] ?? 1;

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(12),

                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: AppColors.border,
                    ),
                  ),

                  child: Row(
                    children: [

                      // IMAGE
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),

                        child: Image.network(
                          image,
                          width: 82,
                          height: 82,
                          fit: BoxFit.cover,

                          errorBuilder: (_, __, ___) {
                            return Container(
                              width: 82,
                              height: 82,
                              color: AppColors.border,

                              child: const Icon(
                                Icons.image_not_supported,
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(width: 12),

                      // PRODUCT INFO
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [

                            Text(
                              name,

                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,

                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              'Size: $size  Color: $color',

                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              '\$${price.toStringAsFixed(2)}',

                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // QUANTITY
                      Row(
                        children: [

                          IconButton(
                            onPressed: () async {

                              if (quantity > 1) {

                                await doc.reference.update({
                                  'quantity': quantity - 1,
                                });

                              } else {

                                await doc.reference.delete();
                              }
                            },

                            icon: const Icon(
                              Icons.remove_circle_outline,
                            ),
                          ),

                          Text('$quantity'),

                          IconButton(
                            onPressed: () async {

                              await doc.reference.update({
                                'quantity': quantity + 1,
                              });
                            },

                            icon: const Icon(
                              Icons.add_circle_outline,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: 18),

              // TOTAL BOX
              Container(
                padding: const EdgeInsets.all(18),

                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: AppColors.border,
                  ),
                ),

                child: Column(
                  children: [

                    _row('Subtotal', subtotal),

                    _row('Shipping', shipping),

                    const Divider(),

                    _row(
                      'Total',
                      total,
                      bold: true,
                    ),

                    const SizedBox(height: 18),

                    FilledButton(
                      onPressed: () {

                        Navigator.push(
                          context,

                          MaterialPageRoute(
                            builder: (_) => CheckoutPage(
                              total: total,
                            ),
                          ),
                        );
                      },

                      child: const Text(
                        'Proceed to Checkout',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(
      String label,
      double value, {
        bool bold = false,
      }) {

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,

        children: [

          Text(
            label,

            style: TextStyle(
              color: bold
                  ? AppColors.text
                  : AppColors.textMuted,
            ),
          ),

          Text(
            '\$${value.toStringAsFixed(2)}',

            style: TextStyle(
              fontWeight:
              bold ? FontWeight.bold : FontWeight.normal,

              fontSize: bold ? 19 : 15,
            ),
          ),
        ],
      ),
    );
  }
}