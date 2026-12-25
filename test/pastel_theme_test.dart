// P-0.1 / P-0.2 · AC-0.1 / AC-0.2 — Pastel Rose & Creme tema token'ları ve PastelBackdrop widget testleri.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/pastel_backdrop.dart';
import 'package:vardrop/core/widgets/whering_bottom_nav.dart';

void main() {
  group('Pastel Rose & Creme Design System (AC-0.1 / AC-0.2)', () {
    test('AppColors exposes Pastel Rose & Creme palette tokens', () {
      expect(AppColors.background, const Color(0xFFFFFBF8));
      expect(AppColors.brandForest, const Color(0xFFF0AAB9));
      expect(AppColors.brandSandSoft, const Color(0xFFFCE6EB));
      expect(AppColors.inkPrimary, const Color(0xFF462E35));
    });

    testWidgets('PastelBackdrop renders child over custom pastel pattern',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PastelBackdrop(
              child: Center(child: Text('VarDrop Pastel')),
            ),
          ),
        ),
      );

      expect(find.text('VarDrop Pastel'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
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
