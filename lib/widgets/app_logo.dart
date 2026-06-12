import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  final double width;
  final double height;

  const AppLogo({
    super.key,
    this.width = 300,
    this.height= 300,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/finallogo.png',
      width: width,
      height: height,
      fit: BoxFit.contain,
    );
  }
}