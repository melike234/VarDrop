// P-0.2 & P-0.3 (0. Çekirdek Tasarım · 2. ve 3. Prompt) · [EDİTORYAL ARKA PLAN] — Saf beyaz, göz yormayan minimalist zemin sarmalayıcısı.
import 'package:flutter/material.dart';
import 'package:vardrop/core/theme/app_theme.dart';

/// Minimalist editoryal estetiğe uygun sade beyaz arka plan sarmalayıcısı.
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
