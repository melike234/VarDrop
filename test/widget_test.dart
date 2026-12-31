// AC-1.2 & AC-1.5 (1. Modül: Giriş · 2. ve 5. Kabul Kriteri · P-1.3) — Oturumsuz kullanıcının Türkçe LoginScreen yönlendirme testi.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/app.dart';
import 'package:vardrop/features/admin_analytics/providers/admin_analytics_provider.dart';
import 'package:vardrop/features/auth/providers/auth_provider.dart';
import 'package:vardrop/features/discover/providers/discover_provider.dart';
import 'package:vardrop/features/moderation/providers/moderation_provider.dart';
import 'package:vardrop/features/outfits/providers/outfit_provider.dart';
import 'package:vardrop/features/style_assistant/providers/style_assistant_provider.dart';
import 'package:vardrop/features/wardrobe/providers/catalog_provider.dart';
import 'package:vardrop/features/wardrobe/providers/wardrobe_provider.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('unauthenticated user lands on Turkish LoginScreen',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => AuthProvider(firebaseReady: false),
          ),
          ChangeNotifierProvider(
            create: (_) => CatalogProvider(firebaseReady: false),
          ),
          ChangeNotifierProvider(
            create: (_) => WardrobeProvider(firebaseReady: false),
          ),
          ChangeNotifierProvider(
            create: (_) => OutfitProvider(firebaseReady: false),
          ),
          ChangeNotifierProvider(
            create: (_) => DiscoverProvider(firebaseReady: false),
          ),
          ChangeNotifierProvider(
            create: (_) => StyleAssistantProvider(firebaseReady: false),
          ),
          ChangeNotifierProvider(
            create: (_) => ModerationProvider(firebaseReady: false),
          ),
          ChangeNotifierProvider(
            create: (_) => AdminAnalyticsProvider(firebaseReady: false),
          ),
        ],
        child: const VarDropApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('VARDROP'), findsOneWidget);
    expect(find.text('Giriş Yap'), findsAtLeastNWidgets(1));
    expect(find.text('Test Hesabı Seç (11 Hazır Kullanıcı)'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });
}
