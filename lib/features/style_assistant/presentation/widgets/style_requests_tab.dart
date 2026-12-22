// [STİL SORULARI SEKMESİ] — 1 soru - 1 stilist yanıtı kart listesi.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_empty_view.dart';
import 'package:vardrop/core/widgets/app_loading_view.dart';
import 'package:vardrop/core/widgets/app_network_image.dart';
import 'package:vardrop/features/auth/providers/auth_provider.dart';
import 'package:vardrop/features/style_assistant/providers/style_assistant_provider.dart';
import 'package:vardrop/features/wardrobe/models/wardrobe_item_model.dart';
import 'package:vardrop/features/wardrobe/providers/catalog_provider.dart';
import 'package:vardrop/features/wardrobe/providers/wardrobe_provider.dart';

/// Ekran 13 — Stil Danışmanına Sor / Stil Taleplerim (1 Soru + 1 Stylist Yanıtı).
class StyleRequestsTab extends StatelessWidget {
  const StyleRequestsTab({super.key});

  Future<void> _openAskSheet(BuildContext context) async {
    final catalog = context.read<CatalogProvider>();
    final wardrobe = context.read<WardrobeProvider>();
    final auth = context.read<AuthProvider>();
    final questionCtrl = TextEditingController();
    var occasionId = catalog.occasions.first.id;
    WardrobeItemModel? linkedItem = wardrobe.activeItems.isNotEmpty
        ? wardrobe.activeItems.first
        : null;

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
                'Stil Danışmanına Sor',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              if (wardrobe.activeItems.isNotEmpty) ...[
                DropdownButtonFormField<WardrobeItemModel?>(
                  initialValue: linkedItem,
                  decoration: const InputDecoration(
                    hintText: 'İlgili dolap parçası (opsiyonel)',
                  ),
                  items: [
                    const DropdownMenuItem<WardrobeItemModel?>(
                      value: null,
                      child: Text('Parça seçmeden sor'),
                    ),
                    ...wardrobe.activeItems.map(
                      (i) => DropdownMenuItem<WardrobeItemModel?>(
                        value: i,
                        child: Text(i.title, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                  onChanged: (v) => setModalState(() => linkedItem = v),
                ),
                const SizedBox(height: 10),
              ],
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: catalog.occasions.map((occ) {
                  final sel = occasionId == occ.id;
                  return ChoiceChip(
                    label: Text(occ.name),
                    selected: sel,
                    showCheckmark: false,
                    selectedColor: AppColors.inkPrimary,
                    backgroundColor: AppColors.surfaceTile,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      color: sel ? AppColors.background : AppColors.inkPrimary,
                    ),
                    shape: const StadiumBorder(side: BorderSide.none),
                    onSelected: (_) =>
                        setModalState(() => occasionId = occ.id),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: questionCtrl,
                maxLines: 3,
                maxLength: 300,
                decoration: const InputDecoration(
                  hintText:
                      'Örn. Bu parçayı bir akşam daveti için hangi renk ve ayakkabıyla tamamlamalıyım?',
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  if (questionCtrl.text.trim().length < 10) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(
                        content: Text('Lütfen en az 10 karakterli bir soru yazın.'),
                      ),
                    );
                    return;
                  }
                  Navigator.of(ctx).pop(true);
                },
                child: const Text('Talebi Gönder'),
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final ok = await context.read<StyleAssistantProvider>().submitQuestion(
          userName: auth.currentUser?.displayName ?? 'Üye',
          occasionId: occasionId,
          question: questionCtrl.text,
          linkedItem: linkedItem,
        );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Sorun stil danışmanlarına iletildi!'
              : 'Talep oluşturulurken hata oluştu.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final assistant = context.watch<StyleAssistantProvider>();
    final catalog = context.watch<CatalogProvider>();
    final requests = assistant.myRequests;

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAskSheet(context),
        backgroundColor: AppColors.brandLime,
        foregroundColor: AppColors.inkPrimary,
        icon: const Icon(Icons.question_answer_outlined),
        label: const Text(
          'Danışmana Sor',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: assistant.isLoading
          ? const AppLoadingView(message: 'Stil taleplerin yükleniyor...')
          : requests.isEmpty
              ? AppEmptyView(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'Henüz stil talebin yok',
                  subtitle:
                      'Dolabındaki bir parçayı seçip uzman stil danışmanlarından kombin tavsiyesi isteyebilirsin.',
                  actionLabel: '+ İlk Sorunu Sor',
                  onAction: () => _openAskSheet(context),
                )
              : RefreshIndicator(
                  color: AppColors.inkPrimary,
                  onRefresh: assistant.loadMyRequests,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 84),
                    itemCount: requests.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final req = requests[index];
                      final occName =
                          catalog.occasionById(req.occasionId)?.name ?? 'Günlük';

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceTile,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                if (req.itemImageUrl != null) ...[
                                  SizedBox(
                                    width: 48,
                                    height: 48,
                                    child: AppNetworkImage(
                                      imageUrl: req.itemImageUrl!,
                                      borderRadius: 12,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                ],
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '$occName İçin Stil Sorusu',
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: req.isAnswered
                                              ? AppColors.successSoft
                                              : AppColors.brandLavenderSoft,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          req.isAnswered
                                              ? 'Yanıtlandı ✓'
                                              : 'Danışman Yanıtı Bekleniyor',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: req.isAnswered
                                                ? AppColors.success
                                                : AppColors.inkPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (!req.isAnswered)
                                  IconButton(
                                    tooltip: 'Talebi Sil',
                                    onPressed: () =>
                                        assistant.deleteOpenRequest(req.id),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 18,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              req.question,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            if (req.isAnswered) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Stil Danışmanı ${req.stylistName ?? ''}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      req.answer ?? '',
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                    if (req.recommendedColorIds.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 6,
                                        children: req.recommendedColorIds.map((
                                          cid,
                                        ) {
                                          final c = catalog.colorById(cid);
                                          return Chip(
                                            visualDensity:
                                                VisualDensity.compact,
                                            avatar: CircleAvatar(
                                              backgroundColor: c.colorValue,
                                            ),
                                            label: Text(
                                              c.name,
                                              style: const TextStyle(
                                                fontSize: 11,
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
