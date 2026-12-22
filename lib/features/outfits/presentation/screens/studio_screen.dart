// [KOMBİN STÜDYOSU EKRANI] — Beni Giydir, Bugün Ne Giysem ve Kayıtlı Kombinler sekmeleri.
import 'package:flutter/material.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/features/outfits/presentation/widgets/dress_me_tab.dart';
import 'package:vardrop/features/outfits/presentation/widgets/saved_outfits_tab.dart';
import 'package:vardrop/features/outfits/presentation/widgets/today_suggestion_tab.dart';

/// Whering `Stüdyo` ana ekranı: `Dress Me` | `Bugün Ne Giysem?` | `Kombinlerim` sekmeleri.
class StudioScreen extends StatefulWidget {
  const StudioScreen({super.key});

  @override
  State<StudioScreen> createState() => _StudioScreenState();
}

class _StudioScreenState extends State<StudioScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Stüdyo'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.inkPrimary,
          unselectedLabelColor: AppColors.inkSecondary,
          indicatorColor: AppColors.inkPrimary,
          indicatorWeight: 2.2,
          labelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          tabs: const [
            Tab(text: 'Dress Me'),
            Tab(text: 'Bugün Ne Giysem?'),
            Tab(text: 'Kombinlerim'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          const DressMeTab(),
          const TodaySuggestionTab(),
          SavedOutfitsTab(
            onSwitchToDressMe: () => _tabController.animateTo(0),
          ),
        ],
      ),
    );
  }
}
