import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class Loader extends StatelessWidget {
  final double size;
  final Color? color;
  final double strokeWidth;

  const Loader({
    super.key,
    this.size = 28.0,
    this.color,
    this.strokeWidth = 3.0,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: size,
        height: size,
        child: CircularProgressIndicator(
          strokeWidth: strokeWidth,
          valueColor: AlwaysStoppedAnimation<Color>(color ?? AppColors.rosePink),
        ),
      ),
    );
  }
}
