// P-3.3 / P-0.2 · [KOMBİN STÜDYOSU EKRANI] — Gidilecek Yere Göre, Beni Giydir ve Takvim sekmeleri.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/pastel_backdrop.dart';
import 'package:vardrop/features/outfits/presentation/screens/calendar_screen.dart';
import 'package:vardrop/features/outfits/presentation/widgets/dress_me_tab.dart';
import 'package:vardrop/features/outfits/presentation/widgets/today_suggestion_tab.dart';

/// Sade `Kombinler` ana ekranı:
/// `Gidilecek Yere Göre` | `Beni Giydir` | `Takvim` + üstte Stil Asistanı kısayolu.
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
        centerTitle: false,
        title: Text(
          'Kombinler',
          style: AppTheme.displaySerif(fontSize: 23, fontWeight: FontWeight.w500),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              style: TextButton.styleFrom(
                backgroundColor: AppColors.surfaceCard,
                foregroundColor: AppColors.inkPrimary,
                side: const BorderSide(color: AppColors.borderHairline),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => context.push('/assistant'),
              icon: const Icon(Icons.palette_outlined, size: 16),
              label: const Text(
                'Stil Asistanı',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.inkPrimary,
          unselectedLabelColor: AppColors.inkSecondary,
          indicatorColor: AppColors.brandForest,
          indicatorWeight: 2,
          dividerColor: AppColors.borderHairline,
          labelStyle: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
          tabs: const [
            Tab(text: 'Gidilecek Yere Göre'),
            Tab(text: 'Beni Giydir'),
            Tab(text: 'Takvim'),
          ],
        ),
      ),
      body: PastelBackdrop(
        child: TabBarView(
          controller: _tabController,
          children: const [
            TodaySuggestionTab(),
            DressMeTab(),
            CalendarScreen(embedded: true),
          ],
        ),
      ),
    );
  }
}
