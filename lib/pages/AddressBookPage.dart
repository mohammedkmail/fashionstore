import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/theme/app_colors.dart';

class AddressBookPage extends StatefulWidget {
  const AddressBookPage({super.key});

  @override
  State<AddressBookPage> createState() => _AddressBookPageState();
}

class _AddressBookPageState extends State<AddressBookPage> {
  final countryController = TextEditingController();
  final cityController = TextEditingController();
  final streetController = TextEditingController();

  String? get uid => FirebaseAuth.instance.currentUser?.uid;

  Future<void> addAddress() async {
    if (uid == null) return;

    if (countryController.text.trim().isEmpty ||
        cityController.text.trim().isEmpty ||
        streetController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('Address Book')
        .add({
      'country': countryController.text.trim(),
      'city': cityController.text.trim(),
      'street': streetController.text.trim(),
    });

    countryController.clear();
    cityController.clear();
    streetController.clear();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Address added successfully')),
    );
  }

  Future<void> deleteAddress(String docId) async {
    if (uid == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('Address Book')
        .doc(docId)
        .delete();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Address deleted')),
    );
  }

  @override
  void dispose() {
    countryController.dispose();
    cityController.dispose();
    streetController.dispose();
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

    final addressRef = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('Address Book');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Address Book'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          TextField(
            controller: countryController,
            decoration: const InputDecoration(
              labelText: 'Country',
              prefixIcon: Icon(Icons.public),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: cityController,
            decoration: const InputDecoration(
              labelText: 'City',
              prefixIcon: Icon(Icons.location_city),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: streetController,
            decoration: const InputDecoration(
              labelText: 'Street',
              prefixIcon: Icon(Icons.signpost),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: addAddress,
            icon: const Icon(Icons.add_location_alt),
            label: const Text('Add Address'),
          ),
          const SizedBox(height: 24),
          StreamBuilder<QuerySnapshot>(
            stream: addressRef.snapshots(),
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

              final addresses = snapshot.data!.docs;

              if (addresses.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: Text('No addresses yet'),
                  ),
                );
              }

              return Column(
                children: addresses.map((doc) {
                  final address = doc.data() as Map<String, dynamic>;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '${address['country'] ?? ''}, ${address['city'] ?? ''} - ${address['street'] ?? ''}',
                          ),
                        ),
                        IconButton(
                          onPressed: () => deleteAddress(doc.id),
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