import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/theme/app_colors.dart';
import '../widgets/app_logo3.dart';
import '../widgets/primary_button.dart';

import 'forgot_password_page.dart';
import 'main_navigation_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() =>
      _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  final emailController =
  TextEditingController();

  final passwordController =
  TextEditingController();

  Future<void> login() async {

    if (emailController.text
        .trim()
        .isEmpty ||

        passwordController.text
            .trim()
            .isEmpty) {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(
          content: Text(
            'Please enter email and password',
          ),
        ),
      );

      return;
    }

    try {

      final credential =
      await FirebaseAuth.instance
          .signInWithEmailAndPassword(

        email:
        emailController.text.trim(),

        password:
        passwordController.text.trim(),
      );

      final user = credential.user!;

      // UPDATE ONLY EMAIL
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({

        'email':
        user.email ??
            emailController.text.trim(),

      }, SetOptions(merge: true));

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(

        context,

        MaterialPageRoute(
          builder: (_) =>
          const MainNavigationPage(),
        ),

            (_) => false,
      );

    } on FirebaseAuthException catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(
          content: Text(
            e.message ??
                'Login Failed',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {

    emailController.dispose();

    passwordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        toolbarHeight: 120,

        centerTitle: true,

        elevation: 0,

        backgroundColor:
        Colors.transparent,

        title: const Padding(
          padding:
          EdgeInsets.only(top: 18),

          child: AppLogo(),
        ),
      ),

      body: ListView(
        padding:
        const EdgeInsets.all(22),

        children: [

          const SizedBox(height: 10),

          const Text(
            'Welcome Back',

            style: TextStyle(
              fontSize: 34,

              fontWeight:
              FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Login to continue shopping premium menswear.',

            style: TextStyle(
              color:
              AppColors.textMuted,
            ),
          ),

          const SizedBox(height: 28),

          TextField(
            controller:
            emailController,

            keyboardType:
            TextInputType.emailAddress,

            decoration:
            const InputDecoration(
              labelText: 'Email',

              prefixIcon:
              Icon(
                Icons.email_outlined,
              ),
            ),
          ),

          const SizedBox(height: 14),

          TextField(
            controller:
            passwordController,

            obscureText: true,

            decoration:
            const InputDecoration(
              labelText:
              'Password',

              prefixIcon:
              Icon(
                Icons.lock_outline,
              ),
            ),
          ),

          Align(
            alignment:
            Alignment.centerRight,

            child: TextButton(

              onPressed: () {

                Navigator.push(

                  context,

                  MaterialPageRoute(
                    builder: (_) =>
                    const ForgotPasswordPage(),
                  ),
                );
              },

              child: const Text(
                'Forgot Password?',

                style: TextStyle(
                  color:
                  AppColors.primary,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          PrimaryButton(
            text: 'Login',

            onPressed: login,
          ),

          const SizedBox(height: 20),

          TextButton(

            onPressed: () {

              Navigator.push(

                context,

                MaterialPageRoute(
                  builder: (_) =>
                  const RegisterPage(),
                ),
              );
            },

            child: const Text(
              'Don\'t have an account? Create one',

              style: TextStyle(
                color:
                AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}