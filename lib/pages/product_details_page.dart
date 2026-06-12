import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/theme/app_colors.dart';
import '../models/product.dart';

class ProductDetailsPage extends StatefulWidget {
  final Product product;

  const ProductDetailsPage({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailsPage> createState() =>
      _ProductDetailsPageState();
}

class _ProductDetailsPageState
    extends State<ProductDetailsPage> {
  String? size;
  String? color;
  int quantity = 1;

  @override
  void initState() {
    super.initState();

    size = widget.product.sizes.isNotEmpty
        ? widget.product.sizes.first
        : null;

    color = widget.product.colors.isNotEmpty
        ? widget.product.colors.first
        : null;
  }

  Future<void> addToCart() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first')),
      );
      return;
    }

    try {
      final p = widget.product;

      final cartRef = FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('cart')
          .doc('${p.id}_${size ?? ''}_${color ?? ''}');

      final cartDoc = await cartRef.get();

      if (cartDoc.exists) {
        final data = cartDoc.data() as Map<String, dynamic>;
        final currentQuantity = data['quantity'] ?? 1;

        await cartRef.update({
          'quantity': currentQuantity + quantity,
        });
      } else {
        await cartRef.set({
          'productId': p.id,
          'name': p.name,
          'image': p.image,
          'price': p.price,
          'size': size ?? '',
          'color': color ?? '',
          'quantity': quantity,
        });
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added $quantity item(s) to cart')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Details'),
        centerTitle: true,
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(18),
        child: FilledButton.icon(
          onPressed: addToCart,
          icon: const Icon(Icons.shopping_bag_outlined),
          label: Text('Add $quantity to Cart'),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Image.network(
              p.image,
              height: 380,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) {
                return Container(
                  height: 380,
                  color: AppColors.surface,
                  child: const Icon(
                    Icons.image_not_supported_outlined,
                    size: 60,
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 18),

          Text(
            p.name,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              Text(
                '\$${p.price.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 24,
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 10),
              if (p.oldPrice > 0)
                Text(
                  '\$${p.oldPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 18),

          const Text(
            'Quantity',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () {
                    if (quantity > 1) {
                      setState(() {
                        quantity--;
                      });
                    }
                  },
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text(
                  '$quantity',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      quantity++;
                    });
                  },
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'Color',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          Wrap(
            spacing: 10,
            children: p.colors.map((c) {
              return ChoiceChip(
                label: Text(c),
                selected: color == c,
                onSelected: (_) {
                  setState(() {
                    color = c;
                  });
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 18),

          const Text(
            'Size',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          Wrap(
            spacing: 10,
            children: p.sizes.map((s) {
              return ChoiceChip(
                label: Text(s),
                selected: size == s,
                onSelected: (_) {
                  setState(() {
                    size = s;
                  });
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 18),

          const Text(
            'Description',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Text(
            p.description,
            style: const TextStyle(
              color: AppColors.textMuted,
              height: 1.6,
            ),
          ),

          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.workspace_premium_outlined,
                  color: AppColors.primary,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Premium quality, easy returns, and fast delivery.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}