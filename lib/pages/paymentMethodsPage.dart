import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/theme/app_colors.dart';

class PaymentMethodsPage extends StatefulWidget {
  const PaymentMethodsPage({super.key});

  @override
  State<PaymentMethodsPage> createState() => _PaymentMethodsPageState();
}

class _PaymentMethodsPageState extends State<PaymentMethodsPage> {
  final cardNameController = TextEditingController();
  final cardNumberController = TextEditingController();
  final expiryController = TextEditingController();
  final cvvController = TextEditingController();

  String? get uid => FirebaseAuth.instance.currentUser?.uid;

  Future<void> addCard() async {
    if (uid == null) return;

    final name = cardNameController.text.trim();
    final number = cardNumberController.text.trim();
    final expiry = expiryController.text.trim();
    final cvv = cvvController.text.trim();

    if (name.isEmpty || number.isEmpty || expiry.isEmpty || cvv.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    if (number.length != 16 || int.tryParse(number) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Card number must contain 16 digits')),
      );
      return;
    }

    if (cvv.length != 3 || int.tryParse(cvv) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('CVV must contain 3 digits')),
      );
      return;
    }

    if (!RegExp(r'^\d{2}/\d{2}$').hasMatch(expiry)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Expiry date must be in MM/YY format')),
      );
      return;
    }

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('paymentMethods')
        .add({
      'name': name,
      'number': number,
      'expiry': expiry,
      'cvv': cvv,
    });

    cardNameController.clear();
    cardNumberController.clear();
    expiryController.clear();
    cvvController.clear();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Card added successfully')),
    );
  }

  Future<void> deleteCard(String docId) async {
    if (uid == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('paymentMethods')
        .doc(docId)
        .delete();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Card deleted')),
    );
  }

  String hiddenCardNumber(dynamic numberValue) {
    final number = (numberValue ?? '').toString();

    if (number.length < 4) {
      return '**** **** ****';
    }

    return '**** **** **** ${number.substring(number.length - 4)}';
  }

  @override
  void dispose() {
    cardNameController.dispose();
    cardNumberController.dispose();
    expiryController.dispose();
    cvvController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (uid == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login first'),
        ),
      );
    }

    final cardsRef = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('paymentMethods');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Methods'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          TextField(
            controller: cardNameController,
            decoration: const InputDecoration(
              labelText: 'Card Holder Name',
              prefixIcon: Icon(Icons.person),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: cardNumberController,
            keyboardType: TextInputType.number,
            maxLength: 16,
            decoration: const InputDecoration(
              labelText: 'Card Number',
              prefixIcon: Icon(Icons.credit_card),
              counterText: '',
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: expiryController,
                  keyboardType: TextInputType.datetime,
                  maxLength: 5,
                  decoration: const InputDecoration(
                    labelText: 'MM/YY',
                    counterText: '',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: cvvController,
                  keyboardType: TextInputType.number,
                  maxLength: 3,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'CVV',
                    counterText: '',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            '• Card number must contain 16 digits\n'
                '• CVV must contain 3 digits\n'
                '• Expiry date format: MM/YY\n'
                '• All fields are required',
            style: TextStyle(
              color: AppColors.textMuted,
              height: 1.5,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: addCard,
            icon: const Icon(Icons.add_card),
            label: const Text('Add Card'),
          ),
          const SizedBox(height: 24),
          StreamBuilder<QuerySnapshot>(
            stream: cardsRef.snapshots(),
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

              final cards = snapshot.data!.docs;

              if (cards.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: Text('No payment cards added'),
                  ),
                );
              }

              return Column(
                children: cards.map((doc) {
                  final card = doc.data() as Map<String, dynamic>;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.credit_card,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                card['name'] ?? '',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(hiddenCardNumber(card['number'])),
                              Text(
                                'Expiry: ${card['expiry'] ?? ''}',
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => deleteCard(doc.id),
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}