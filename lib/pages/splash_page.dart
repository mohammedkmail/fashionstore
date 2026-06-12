import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../widgets/app_logo.dart';
import 'onboarding_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const OnboardingPage()));
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppLogo(width: 300,height: 500),
            SizedBox(height: 18),
            Text('Welcome in ourStore ', style: TextStyle(color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }
}




