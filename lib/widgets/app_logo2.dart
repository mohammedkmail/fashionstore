import 'package:flutter/material.dart';

class AppLogo2 extends StatelessWidget {
  final double width;
  final double height;

  const AppLogo2({
    super.key,
    this.width = 550,
    this.height= 500,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/mainlogo.png',
      width: width,
      height: height,
      fit: BoxFit.contain,
    );
  }
}