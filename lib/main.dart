// [BAŞLANGIÇ NOKTASI] — Firebase'i başlatır ve VarDrop uygulamasını çalıştırır.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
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
import 'package:vardrop/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var firebaseReady = false;
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    firebaseReady = true;
  } catch (e) {
    if (Firebase.apps.isNotEmpty) {
      firebaseReady = true;
    } else {
      debugPrint('Firebase başlatma hatası: $e');
    }
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(firebaseReady: firebaseReady),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              CatalogProvider(firebaseReady: firebaseReady)..loadCatalogs(),
        ),
        ChangeNotifierProxyProvider<AuthProvider, WardrobeProvider>(
          create: (_) => WardrobeProvider(firebaseReady: firebaseReady),
          update: (_, auth, wardrobe) {
            final provider =
                wardrobe ?? WardrobeProvider(firebaseReady: firebaseReady);
            provider.syncUser(auth.currentUser?.uid);
            return provider;
          },
        ),
        ChangeNotifierProxyProvider<AuthProvider, OutfitProvider>(
          create: (_) => OutfitProvider(firebaseReady: firebaseReady),
          update: (_, auth, outfits) {
            final provider =
                outfits ?? OutfitProvider(firebaseReady: firebaseReady);
            provider.syncUser(auth.currentUser);
            return provider;
          },
        ),
        ChangeNotifierProxyProvider<AuthProvider, DiscoverProvider>(
          create: (_) => DiscoverProvider(firebaseReady: firebaseReady),
          update: (_, auth, discover) {
            final provider =
                discover ?? DiscoverProvider(firebaseReady: firebaseReady);
            provider.syncUser(auth.currentUser?.uid);
            return provider;
          },
        ),
        ChangeNotifierProxyProvider<AuthProvider, StyleAssistantProvider>(
          create: (_) => StyleAssistantProvider(firebaseReady: firebaseReady),
          update: (_, auth, assistant) {
            final provider = assistant ??
                StyleAssistantProvider(firebaseReady: firebaseReady);
            provider.syncUser(auth.currentUser?.uid);
            return provider;
          },
        ),
        ChangeNotifierProvider(
          create: (_) => ModerationProvider(firebaseReady: firebaseReady),
        ),
        ChangeNotifierProxyProvider<AuthProvider, AdminAnalyticsProvider>(
          create: (_) => AdminAnalyticsProvider(firebaseReady: firebaseReady),
          update: (_, auth, adminProv) {
            final provider = adminProv ??
                AdminAnalyticsProvider(firebaseReady: firebaseReady);
            provider.syncUser(auth.currentUser?.uid);
            return provider;
          },
        ),
      ],
      child: const VarDropApp(),
    ),
  );
}
