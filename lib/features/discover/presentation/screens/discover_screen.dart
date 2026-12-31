// P-4.3 & P-4.4 (4. Modül: Keşfet · 3. ve 4. Prompt) · [KEŞFET EKRANI] — 40 onaylı kombin akışı, beğeni, 👎/⚠️ geri bildirim, Parçaları Gör ve Beğendiklerim.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/constants/app_roles.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_empty_view.dart';
import 'package:vardrop/core/widgets/app_error_view.dart';
import 'package:vardrop/core/widgets/app_loading_view.dart';
import 'package:vardrop/core/widgets/app_network_image.dart';
import 'package:vardrop/core/widgets/pastel_backdrop.dart';
import 'package:vardrop/features/auth/providers/auth_provider.dart';
import 'package:vardrop/features/discover/models/discover_models.dart';
import 'package:vardrop/features/discover/presentation/widgets/outfit_breakdown_sheet.dart';
import 'package:vardrop/features/discover/providers/discover_provider.dart';
import 'package:vardrop/features/wardrobe/providers/catalog_provider.dart';

/// Ekran 10 — Whering Sosyal Keşfet Akışı + "Parçaları Gör" + Klasöre Kaydet + Şikayet.
class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  void _openBreakdown(BuildContext context, DiscoverPostModel post) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => OutfitBreakdownSheet(post: post),
    );
  }

  Future<void> _openReportDialog(
    BuildContext context,
    DiscoverPostModel post,
  ) async {
    String selectedReason = 'inappropriate';
    final detailsCtrl = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Gönderiyi Şikayet Et'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selectedReason,
                items: const [
                  DropdownMenuItem(
                    value: 'inappropriate',
                    child: Text('Uygunsuz İçerik'),
                  ),
                  DropdownMenuItem(
                    value: 'spam',
                    child: Text('Spam / Yanıltıcı'),
                  ),
                  DropdownMenuItem(
                    value: 'broken_link',
                    child: Text('Bozuk Ürün Linki'),
                  ),
                  DropdownMenuItem(
                    value: 'other',
                    child: Text('Diğer'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setDialogState(() => selectedReason = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: detailsCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Ek açıklama (opsiyonel)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Vazgeç'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text(
                'Gönder',
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final ok = await context.read<DiscoverProvider>().reportPost(
          post: post,
          reason: selectedReason,
          details: detailsCtrl.text,
        );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Şikayetiniz moderatör ekibine iletildi.'
              : 'Şikayet gönderilemedi.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final discover = context.watch<DiscoverProvider>();
    final catalog = context.watch<CatalogProvider>();
    final auth = context.watch<AuthProvider>();
    final posts = discover.filteredPosts;
    final canCreateLookbook =
        auth.hasAnyRole([AppRoles.stylist, AppRoles.admin]);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        centerTitle: false,
        title: Text(
          'Keşfet',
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
              onPressed: () => context.push('/collections'),
              icon: const Icon(Icons.favorite_border_rounded, size: 16),
              label: Text(
                'Beğendiklerim (${discover.likes.length})',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
      body: PastelBackdrop(
        child: SafeArea(
          child: Column(
          children: [
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                children: [
                  ChoiceChip(
                    label: const Text('Tümü'),
                    selected: discover.selectedOccasionId == null,
                    showCheckmark: false,
                    selectedColor: AppColors.inkPrimary,
                    backgroundColor: AppColors.surfaceTile,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: discover.selectedOccasionId == null
                          ? AppColors.background
                          : AppColors.inkPrimary,
                    ),
                    shape: const StadiumBorder(side: BorderSide.none),
                    onSelected: (_) => discover.selectOccasion(null),
                  ),
                  const SizedBox(width: 8),
                  ...catalog.occasions.map((occ) {
                    final sel = discover.selectedOccasionId == occ.id;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(occ.name),
                        selected: sel,
                        showCheckmark: false,
                        selectedColor: AppColors.inkPrimary,
                        backgroundColor: AppColors.surfaceTile,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: sel
                              ? AppColors.background
                              : AppColors.inkPrimary,
                        ),
                        shape: const StadiumBorder(side: BorderSide.none),
                        onSelected: (_) =>
                            discover.selectOccasion(sel ? null : occ.id),
                      ),
                    );
                  }),
                ],
              ),
            ),
            Expanded(
              child: discover.isLoading
                  ? const AppLoadingView(message: 'Keşfet akışı yükleniyor...')
                  : discover.errorMessage != null && discover.posts.isEmpty
                      ? AppErrorView(
                          message: discover.errorMessage!,
                          onRetry: discover.loadAll,
                        )
                      : posts.isEmpty
                          ? AppEmptyView(
                              icon: Icons.public_outlined,
                              title: 'Henüz yayınlanmış kombin yok',
                              subtitle: canCreateLookbook
                                  ? 'Stylist Stüdyosu üzerinden ilk parçalı Lookbook kombinini yayınlayabilirsin.'
                                  : 'Stil danışmanlarının onaylı kombinleri burada listelenecek.',
                              actionLabel: canCreateLookbook
                                  ? 'Stylist Stüdyosu\'na Git'
                                  : 'Klasörlerime Göz At',
                              onAction: () => context.push(
                                canCreateLookbook ? '/stylist' : '/collections',
                              ),
                            )
                          : RefreshIndicator(
                              color: AppColors.inkPrimary,
                              onRefresh: discover.loadAll,
                              child: ListView.separated(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 10, 16, 28),
                                itemCount: posts.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 18),
                                itemBuilder: (context, index) {
                                  final post = posts[index];
                                  final occName = catalog
                                          .occasionById(post.occasionId)
                                          ?.name ??
                                      'Günlük';
                                  final liked = discover.isLiked(post.id);

                                  return Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceCard,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: AppColors.borderHairline,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            14,
                                            12,
                                            8,
                                            10,
                                          ),
                                          child: Row(
                                            children: [
                                              CircleAvatar(
                                                radius: 17,
                                                backgroundColor:
                                                    AppColors.brandLavenderSoft,
                                                child: Text(
                                                  post.authorName.isNotEmpty
                                                      ? post.authorName[0]
                                                          .toUpperCase()
                                                      : 'S',
                                                  style: const TextStyle(
                                                    color: AppColors.inkPrimary,
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      post.authorHandle,
                                                      style: const TextStyle(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                    Text(
                                                      'Stil Danışmanı · $occName',
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .labelMedium,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              IconButton(
                                                tooltip: 'Şikayet Et',
                                                onPressed: () =>
                                                    _openReportDialog(
                                                  context,
                                                  post,
                                                ),
                                                icon: const Icon(
                                                  Icons.report_problem_outlined,
                                                  size: 19,
                                                  color: AppColors.inkSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                          child: AspectRatio(
                                            aspectRatio: 0.92,
                                            child: Stack(
                                              children: [
                                                Positioned.fill(
                                                  child: AppNetworkImage(
                                                    imageUrl: post.imageUrl,
                                                    borderRadius: 18,
                                                  ),
                                                ),
                                                if (discover.hasBreakdown(post.id))
                                                  Positioned(
                                                    right: 10,
                                                    bottom: 10,
                                                    child: ElevatedButton.icon(
                                                      style: ElevatedButton
                                                          .styleFrom(
                                                        minimumSize:
                                                            const Size(124, 36),
                                                        padding: const EdgeInsets
                                                            .symmetric(
                                                          horizontal: 14,
                                                        ),
                                                      ),
                                                      onPressed: () =>
                                                          _openBreakdown(
                                                        context,
                                                        post,
                                                      ),
                                                      icon: const Icon(
                                                        Icons.layers_outlined,
                                                        size: 16,
                                                      ),
                                                      label: const Text(
                                                        'Parçaları Gör',
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            14,
                                            12,
                                            14,
                                            14,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  InkWell(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      999,
                                                    ),
                                                    onTap: () => discover
                                                        .toggleLike(post),
                                                    child: Padding(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        vertical: 4,
                                                        horizontal: 4,
                                                      ),
                                                      child: Row(
                                                        children: [
                                                          Icon(
                                                            liked
                                                                ? Icons
                                                                    .favorite_rounded
                                                                : Icons
                                                                    .favorite_border_rounded,
                                                            size: 21,
                                                            color: liked
                                                                ? AppColors.like
                                                                : AppColors
                                                                    .inkPrimary,
                                                          ),
                                                          const SizedBox(
                                                            width: 5,
                                                          ),
                                                          Text(
                                                            '${post.likeCount}',
                                                            style: AppTheme
                                                                .telemetryMono(
                                                              fontSize: 12.5,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 14),
                                                  InkWell(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      999,
                                                    ),
                                                    onTap: () async {
                                                      final already =
                                                          discover.isDisliked(
                                                        post.id,
                                                      );
                                                      if (already) return;
                                                      final ok = await discover
                                                          .dislikePost(post);
                                                      if (!context.mounted) {
                                                        return;
                                                      }
                                                      ScaffoldMessenger.of(
                                                        context,
                                                      ).showSnackBar(
                                                        SnackBar(
                                                          content: Text(
                                                            ok
                                                                ? 'Geri bildirimin alındı — gönderi moderatör incelemesine iletildi.'
                                                                : 'Geri bildirim gönderilemedi.',
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                    child: Padding(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        vertical: 4,
                                                        horizontal: 6,
                                                      ),
                                                      child: Icon(
                                                        discover.isDisliked(
                                                          post.id,
                                                        )
                                                            ? Icons
                                                                .thumb_down_rounded
                                                            : Icons
                                                                .thumb_down_outlined,
                                                        size: 19,
                                                        color:
                                                            discover.isDisliked(
                                                          post.id,
                                                        )
                                                                ? AppColors
                                                                    .error
                                                                : AppColors
                                                                    .inkSecondary,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                post.title,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium,
                                              ),
                                              if (post.description.isNotEmpty)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                    top: 3,
                                                  ),
                                                  child: Text(
                                                    post.description,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodyMedium
                                                        ?.copyWith(
                                                          color: AppColors
                                                              .inkSecondary,
                                                        ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}
