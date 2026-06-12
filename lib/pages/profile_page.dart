import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/theme/app_colors.dart';

import 'aboutus.dart';
import 'AddressBookPage.dart';
import 'admin_panel_page.dart';
import 'login_page.dart';
import 'orders_page.dart';
import 'paymentMethodsPage.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final userRef =
    FirebaseFirestore.instance.collection('users').doc(uid);

    final menu = [
      (
      Icons.shopping_bag_outlined,
      'My Orders',
          () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const OrdersPage(),
        ),
      ),
      ),
      (
      Icons.location_on_outlined,
      'Address Book',
          () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const AddressBookPage(),
        ),
      ),
      ),
      (
      Icons.credit_card,
      'Payment Methods',
          () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const PaymentMethodsPage(),
        ),
      ),
      ),
      (
      Icons.info_outline,
      'About Us',
          () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const AboutUsPage(),
        ),
      ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: userRef.snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final data =
              snapshot.data!.data() as Map<String, dynamic>? ?? {};

          final name = data['name'] ??
              FirebaseAuth.instance.currentUser?.displayName ??
              'User';

          final email = data['email'] ??
              FirebaseAuth.instance.currentUser?.email ??
              '';

          final image = data['image'] ?? '';

          final role = data['role'] ?? 'user';
          final isAdmin = role == 'admin';

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundImage:
                      image.isNotEmpty ? NetworkImage(image) : null,
                      child: image.isEmpty
                          ? const Icon(
                        Icons.person,
                        size: 34,
                      )
                          : null,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            email,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                            ),
                          ),
                          if (isAdmin)
                            const Padding(
                              padding: EdgeInsets.only(top: 4),
                              child: Text(
                                'Admin',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () {
                        final nameController =
                        TextEditingController(text: name);

                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            backgroundColor: AppColors.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(20),
                            ),
                            title: const Text('Edit Username'),
                            content: TextField(
                              controller: nameController,
                              decoration: const InputDecoration(
                                hintText: 'Enter new username',
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () async {
                                  final newName =
                                  nameController.text.trim();

                                  if (newName.isEmpty) {
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Username cannot be empty',
                                        ),
                                      ),
                                    );
                                    return;
                                  }

                                  final user = FirebaseAuth
                                      .instance.currentUser!;

                                  await user.updateDisplayName(newName);

                                  await userRef.set(
                                    {
                                      'name': newName,
                                      'email': user.email ?? email,
                                      'image': image,
                                    },
                                    SetOptions(merge: true),
                                  );

                                  await user.reload();

                                  if (!context.mounted) return;

                                  Navigator.pop(context);

                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Username updated',
                                      ),
                                    ),
                                  );
                                },
                                child: const Text('Save'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              if (isAdmin)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.border,
                    ),
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.admin_panel_settings,
                      color: AppColors.primary,
                    ),
                    title: const Text('Admin Panel'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                          const AdminPanelPage(),
                        ),
                      );
                    },
                  ),
                ),

              ...menu.map(
                    (item) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.border,
                    ),
                  ),
                  child: ListTile(
                    leading: Icon(
                      item.$1,
                      color: AppColors.primary,
                    ),
                    title: Text(item.$2),
                    trailing: const Icon(
                      Icons.chevron_right,
                    ),
                    onTap: item.$3,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize:
                  const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(18),
                  ),
                ),
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();

                  if (!context.mounted) return;

                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LoginPage(),
                    ),
                        (_) => false,
                  );
                },
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
              ),
            ],
          );
        },
      ),
    );
  }
}