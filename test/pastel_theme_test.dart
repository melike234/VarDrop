// AC-0.1 & AC-0.5 (0. Çekirdek Tasarım · 1. ve 5. Kabul Kriteri · P-0.1 / P-0.3) — Minimalist Editoryal tema token'ları, PastelBackdrop ve 4'lü alt menü testleri.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/pastel_backdrop.dart';
import 'package:vardrop/core/widgets/whering_bottom_nav.dart';

void main() {
  group('Minimalist Editorial Design System (AC-0.1 / AC-0.5)', () {
    test('AppColors exposes Minimalist Editorial palette tokens', () {
      expect(AppColors.background, const Color(0xFFFFFFFF));
      expect(AppColors.surfaceTile, const Color(0xFFF4F4F4));
      expect(AppColors.inkPrimary, const Color(0xFF111111));
      expect(AppColors.brandForest, const Color(0xFF111111));
      expect(AppColors.like, const Color(0xFFE50010));
    });

    testWidgets('PastelBackdrop renders child on clean white editorial canvas',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PastelBackdrop(
              child: Center(child: Text('VarDrop H&M')),
            ),
          ),
        ),
      );

      expect(find.text('VarDrop H&M'), findsOneWidget);
      expect(find.byType(ColoredBox), findsWidgets);
    });

    testWidgets('WheringBottomNav displays 4 tabs and switches selection',
        (tester) async {
      var tappedIndex = -1;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: WheringBottomNav(
              currentIndex: 0,
              onTap: (i) => tappedIndex = i,
            ),
          ),
        ),
      );

      expect(find.text('Dolabım'), findsOneWidget);
      expect(find.text('Kombinler'), findsOneWidget);
      expect(find.text('Keşfet'), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);

      await tester.tap(find.text('Keşfet'));
      expect(tappedIndex, 2);
    });
  });
}
