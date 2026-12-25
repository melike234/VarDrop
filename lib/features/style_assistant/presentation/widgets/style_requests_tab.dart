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

  static const List<String> _quickPrompts = [
    'Bunlardan hangisi daha uyumlu olur?',
    'Bu parçanın altına nasıl bir etek/pantolon uyar?',
    'Akşam daveti için hangi ayakkabı ve çanta uyar?',
  ];

  Future<void> _openAskSheet(BuildContext context) async {
    final catalog = context.read<CatalogProvider>();
    final wardrobe = context.read<WardrobeProvider>();
    final auth = context.read<AuthProvider>();
    final questionCtrl = TextEditingController();
    var occasionId = catalog.occasions.first.id;
    final selectedItems = <WardrobeItemModel>[];

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              14,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderHairline,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Stil Danışmanına Sor',
                  style: Theme.of(ctx).textTheme.titleMedium,
                ),
                if (wardrobe.activeItems.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Dolabından Parça Ekle (birden fazla seçebilirsin)',
                        style: Theme.of(ctx).textTheme.labelMedium,
                      ),
                      if (selectedItems.isNotEmpty)
                        Text(
                          '${selectedItems.length} seçili',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 86,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: wardrobe.activeItems.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (ctx, idx) {
                        final item = wardrobe.activeItems[idx];
                        final sel =
                            selectedItems.any((e) => e.id == item.id);
                        return GestureDetector(
                          onTap: () => setModalState(() {
                            if (sel) {
                              selectedItems.removeWhere((e) => e.id == item.id);
                            } else if (selectedItems.length < 5) {
                              selectedItems.add(item);
                            }
                          }),
                          child: Container(
                            width: 74,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceTile,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: sel
                                    ? AppColors.inkPrimary
                                    : AppColors.borderHairline,
                                width: sel ? 2 : 1,
                              ),
                            ),
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: AppNetworkImage(
                                    imageUrl: item.imageUrl,
                                    fit: BoxFit.contain,
                                    borderRadius: 8,
                                    backgroundColor: AppColors.surfaceTile,
                                  ),
                                ),
                                if (sel)
                                  Positioned(
                                    top: 2,
                                    right: 2,
                                    child: Container(
                                      width: 18,
                                      height: 18,
                                      decoration: const BoxDecoration(
                                        color: AppColors.inkPrimary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.check_rounded,
                                        size: 12,
                                        color: AppColors.background,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 12),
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
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _quickPrompts
                      .map(
                        (prompt) => ActionChip(
                          visualDensity: VisualDensity.compact,
                          backgroundColor: AppColors.surfaceTile,
                          side: BorderSide.none,
                          label: Text(
                            prompt,
                            style: const TextStyle(fontSize: 11),
                          ),
                          onPressed: () {
                            setModalState(() => questionCtrl.text = prompt);
                          },
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: questionCtrl,
                  maxLines: 3,
                  maxLength: 300,
                  decoration: const InputDecoration(
                    hintText: 'Sorunu buraya yaz veya yukarıdan hazır seç...',
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    if (questionCtrl.text.trim().length < 10) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Lütfen en az 10 karakterli bir soru yazın.',
                          ),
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
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final ok = await context.read<StyleAssistantProvider>().submitQuestion(
          userName: auth.currentUser?.displayName ?? 'Üye',
          occasionId: occasionId,
          question: questionCtrl.text,
          attachedItems: selectedItems,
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
        backgroundColor: AppColors.inkPrimary,
        foregroundColor: AppColors.background,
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

                      return Theme(
                        data: Theme.of(context).copyWith(
                          dividerColor: Colors.transparent,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.surfaceTile,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ExpansionTile(
                            tilePadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            childrenPadding: const EdgeInsets.fromLTRB(
                              14,
                              0,
                              14,
                              14,
                            ),
                            leading: req.itemImageUrl != null
                                ? SizedBox(
                                    width: 44,
                                    height: 44,
                                    child: AppNetworkImage(
                                      imageUrl: req.itemImageUrl!,
                                      fit: BoxFit.contain,
                                      borderRadius: 10,
                                      backgroundColor: AppColors.background,
                                    ),
                                  )
                                : const CircleAvatar(
                                    radius: 20,
                                    backgroundColor: AppColors.background,
                                    child: Icon(
                                      Icons.chat_bubble_outline_rounded,
                                      size: 18,
                                      color: AppColors.inkPrimary,
                                    ),
                                  ),
                            title: Text(
                              '$occName İçin Stil Sorusu',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                margin: const EdgeInsets.only(top: 4),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: req.isAnswered
                                      ? AppColors.successSoft
                                      : AppColors.brandLavenderSoft,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  req.isAnswered
                                      ? 'Yanıtlandı ✓'
                                      : 'Yanıt Bekleniyor',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: req.isAnswered
                                        ? AppColors.success
                                        : AppColors.inkPrimary,
                                  ),
                                ),
                              ),
                            ),
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  req.question,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                              if (!req.isAnswered)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton.icon(
                                    onPressed: () =>
                                        assistant.deleteOpenRequest(req.id),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 16,
                                      color: AppColors.error,
                                    ),
                                    label: const Text(
                                      'Talebi Sil',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.error,
                                      ),
                                    ),
                                  ),
                                ),
                              if (req.isAnswered) ...[
                                const SizedBox(height: 10),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                      if (req.recommendedItems.isNotEmpty) ...[
                                        const SizedBox(height: 10),
                                        const Text(
                                          'Önerilen Parçalar',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.inkSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        SizedBox(
                                          height: 92,
                                          child: ListView.separated(
                                            scrollDirection: Axis.horizontal,
                                            itemCount:
                                                req.recommendedItems.length,
                                            separatorBuilder: (_, _) =>
                                                const SizedBox(width: 8),
                                            itemBuilder: (ctx, i) {
                                              final rec =
                                                  req.recommendedItems[i];
                                              return SizedBox(
                                                width: 72,
                                                child: Column(
                                                  children: [
                                                    Expanded(
                                                      child: AppNetworkImage(
                                                        imageUrl: rec.imageUrl,
                                                        fit: BoxFit.contain,
                                                        borderRadius: 10,
                                                        backgroundColor:
                                                            AppColors
                                                                .surfaceTile,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 3),
                                                    Text(
                                                      rec.title,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ],
                                      if (req
                                          .recommendedColorIds.isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 4,
                                          children:
                                              req.recommendedColorIds.map((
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
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
