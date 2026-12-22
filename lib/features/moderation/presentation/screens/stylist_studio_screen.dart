// [STİLİST STÜDYOSU EKRANI] — Stilistlerin Lookbook göndermesi ve stil sorusu yanıtlaması.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_empty_view.dart';
import 'package:vardrop/core/widgets/app_loading_view.dart';
import 'package:vardrop/core/widgets/app_network_image.dart';
import 'package:vardrop/features/auth/providers/auth_provider.dart';
import 'package:vardrop/features/moderation/presentation/widgets/create_lookbook_sheet.dart';
import 'package:vardrop/features/moderation/providers/moderation_provider.dart';
import 'package:vardrop/features/style_assistant/models/style_request_model.dart';
import 'package:vardrop/features/wardrobe/providers/catalog_provider.dart';

/// Ekran 14 — Stylist Stüdyosu (`stylist` ve `admin` erişimli).
class StylistStudioScreen extends StatefulWidget {
  const StylistStudioScreen({super.key});

  @override
  State<StylistStudioScreen> createState() => _StylistStudioScreenState();
}

class _StylistStudioScreenState extends State<StylistStudioScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().currentUser?.uid;
      if (uid != null) {
        context.read<ModerationProvider>().loadStylistDashboard(uid);
      }
    });
  }

  void _openCreateLookbook() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const CreateLookbookSheet(),
    );
  }

  Future<void> _openAnswerSheet(StyleRequestModel req) async {
    final answerCtrl = TextEditingController();
    final catalog = context.read<CatalogProvider>();
    final selectedColors = <String>[];

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${req.userName} İçin Stil Yanıtı',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                req.question,
                style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                      color: AppColors.inkSecondary,
                    ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: answerCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Kombin ve parça önerini yaz...',
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: catalog.colors.map((c) {
                  final sel = selectedColors.contains(c.id);
                  return FilterChip(
                    label: Text(c.name, style: const TextStyle(fontSize: 11.5)),
                    selected: sel,
                    onSelected: (v) {
                      setModalState(() {
                        if (v) {
                          selectedColors.add(c.id);
                        } else {
                          selectedColors.remove(c.id);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () {
                  if (answerCtrl.text.trim().isEmpty) return;
                  Navigator.of(ctx).pop(true);
                },
                child: const Text('Yanıtı Gönder'),
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed != true || !mounted) return;
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    await context.read<ModerationProvider>().answerRequest(
          request: req,
          stylistId: user.uid,
          stylistName: user.displayName,
          answer: answerCtrl.text,
          recommendedColorIds: selectedColors,
        );
  }

  @override
  Widget build(BuildContext context) {
    final mod = context.watch<ModerationProvider>();
    final uid = context.watch<AuthProvider>().currentUser?.uid ?? '';

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Stylist Stüdyosu'),
          bottom: TabBar(
            labelColor: AppColors.inkPrimary,
            unselectedLabelColor: AppColors.inkSecondary,
            indicatorColor: AppColors.inkPrimary,
            tabs: [
              Tab(text: 'Lookbook (${mod.myLookbooks.length})'),
              Tab(text: 'Açık Talepler (${mod.openStyleRequests.length})'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _openCreateLookbook,
          backgroundColor: AppColors.brandLime,
          foregroundColor: AppColors.inkPrimary,
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Yeni Lookbook',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        body: mod.isLoading
            ? const AppLoadingView(message: 'Stylist verileri yükleniyor...')
            : TabBarView(
                children: [
                  mod.myLookbooks.isEmpty
                      ? AppEmptyView(
                          icon: Icons.style_outlined,
                          title: 'Henüz Lookbook paylaşmadın',
                          subtitle:
                              '"Parçaları Gör" destekli ilk kombinini oluşturarak Keşfet akışına katkıda bulun.',
                          actionLabel: '+ Yeni Lookbook',
                          onAction: _openCreateLookbook,
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 84),
                          itemCount: mod.myLookbooks.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final post = mod.myLookbooks[index];
                            return ListTile(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              tileColor: AppColors.surfaceTile,
                              leading: SizedBox(
                                width: 52,
                                height: 52,
                                child: AppNetworkImage(
                                  imageUrl: post.imageUrl,
                                  borderRadius: 12,
                                ),
                              ),
                              title: Text(
                                post.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text('Durum: ${post.status}'),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: () =>
                                    mod.deleteMyLookbook(post.id, uid),
                              ),
                            );
                          },
                        ),
                  mod.openStyleRequests.isEmpty
                      ? const AppEmptyView(
                          icon: Icons.inbox_outlined,
                          title: 'Bekleyen stil talebi yok',
                          subtitle:
                              'Kullanıcıların gönderdiği açık stil soruları burada listelenir.',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 84),
                          itemCount: mod.openStyleRequests.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final req = mod.openStyleRequests[index];
                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceTile,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    req.userName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(req.question),
                                  const SizedBox(height: 10),
                                  SizedBox(
                                    height: 36,
                                    child: ElevatedButton(
                                      onPressed: () => _openAnswerSheet(req),
                                      child: const Text('Yanıtla'),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ],
              ),
      ),
    );
  }
}
