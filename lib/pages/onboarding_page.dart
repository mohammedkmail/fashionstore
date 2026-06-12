import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../widgets/primary_button.dart';
import 'login_page.dart';
import 'register_page.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [

          // Background Image
          Positioned.fill(
            child: Image.network(
              'https://images.unsplash.com/photo-1504593811423-6dd665756598?w=1200',
              fit: BoxFit.cover,
            ),
          ),

          // Dark Overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(.15),
                    Colors.black.withOpacity(.95),
                  ],
                ),
              ),
            ),
          ),

          // Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 20,
              ),

              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  const Spacer(),

                  // TITLE
                  const Text(
                    'Redefine\nYour Style',

                    style: TextStyle(
                      fontSize: 44,
                      height: 1.05,
                      fontWeight:
                      FontWeight.w900,

                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 14),

                  // DESCRIPTION
                  const Text(
                    'Discover premium menswear, smart outfits, exclusive drops, and fast delivery.',

                    style: TextStyle(
                      color:
                      AppColors.textMuted,

                      height: 1.6,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // LOGIN BUTTON
                  PrimaryButton(
                    text: 'Login',

                    icon: Icons.login,

                    onPressed: () =>
                        Navigator.push(
                          context,

                          MaterialPageRoute(
                            builder: (_) =>
                            const LoginPage(),
                          ),
                        ),
                  ),

                  const SizedBox(height: 12),

                  // REGISTER BUTTON
                  OutlinedButton(
                    style:
                    OutlinedButton.styleFrom(
                      minimumSize:
                      const Size(
                        double.infinity,
                        54,
                      ),

                      side: const BorderSide(
                        color:
                        AppColors.primary,
                      ),

                      shape:
                      RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius
                            .circular(18),
                      ),
                    ),

                    onPressed: () =>
                        Navigator.push(
                          context,

                          MaterialPageRoute(
                            builder: (_) =>
                            const RegisterPage(),
                          ),
                        ),

                    child: const Text(
                      'Create Account',

                      style: TextStyle(
                        color:
                        AppColors.primary,

                        fontSize: 16,
                        fontWeight:
                        FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}