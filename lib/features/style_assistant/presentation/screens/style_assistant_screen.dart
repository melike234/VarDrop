// [STİL ASİSTANI EKRANI] — Renk Uyumu ve Stil Danışmanına Sor sekmeleri.
import 'package:flutter/material.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/features/style_assistant/presentation/widgets/color_harmony_tab.dart';
import 'package:vardrop/features/style_assistant/presentation/widgets/style_requests_tab.dart';

/// Alt menü 3. sekmesi (`Stil`): Ekran 12 (Renk Uyumu Motoru) & Ekran 13 (Stil Danışmanına Sor).
class StyleAssistantScreen extends StatelessWidget {
  const StyleAssistantScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Stil Asistanı'),
          bottom: const TabBar(
            labelColor: AppColors.inkPrimary,
            unselectedLabelColor: AppColors.inkSecondary,
            indicatorColor: AppColors.inkPrimary,
            indicatorWeight: 2.2,
            labelStyle: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            tabs: [
              Tab(text: 'Renk Uyumu'),
              Tab(text: 'Danışmana Sor'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            ColorHarmonyTab(),
            StyleRequestsTab(),
          ],
        ),
      ),
    );
  }
}
