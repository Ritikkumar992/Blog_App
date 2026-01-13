import 'package:blog_app/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';

class AuthGradientButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  const AuthGradientButton({super.key, required this.text, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
            colors: [
              AppPallete.gradient1,
              AppPallete.gradient2,
            ],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        ),
        borderRadius: BorderRadius.circular(7)
      ),
      child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            fixedSize: Size(395,55),
            backgroundColor: AppPallete.transparentColor,
            shadowColor: AppPallete.transparentColor
          ),
          onPressed: onPressed,
          child: Text(text, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600))
      ),
    );
  }
}
