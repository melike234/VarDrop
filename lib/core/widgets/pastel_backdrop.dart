// P-0.2 · [EDİTORYAL ARKA PLAN] — H&M tarzı saf beyaz, göz yormayan minimalist zemin sarmalayıcısı.
import 'package:flutter/material.dart';
import 'package:vardrop/core/theme/app_theme.dart';

/// H&M minimalist estetiğine uygun sade beyaz arka plan sarmalayıcısı.
class PastelBackdrop extends StatelessWidget {
  const PastelBackdrop({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: child,
    );
  }
}
