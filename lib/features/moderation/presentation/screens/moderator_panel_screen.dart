// [MODERATÖR PANELİ EKRANI] — Onay bekleyen gönderileri ve şikayetleri yönetme.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/constants/app_roles.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_empty_view.dart';
import 'package:vardrop/core/widgets/app_loading_view.dart';
import 'package:vardrop/core/widgets/app_network_image.dart';
import 'package:vardrop/features/auth/providers/auth_provider.dart';
import 'package:vardrop/features/discover/providers/discover_provider.dart';
import 'package:vardrop/features/moderation/providers/moderation_provider.dart';

/// Ekran 15 — Moderatör Paneli (`moderator` ve `admin` erişimli).
class ModeratorPanelScreen extends StatefulWidget {
  const ModeratorPanelScreen({super.key});

  @override
  State<ModeratorPanelScreen> createState() => _ModeratorPanelScreenState();
}

class _ModeratorPanelScreenState extends State<ModeratorPanelScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ModerationProvider>().loadModerationQueues();
    });
  }

  Future<void> _confirmReject(
    ModerationProvider mod,
    dynamic post,
  ) async {
    final noteCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Gönderiyi Reddet'),
        content: TextField(
          controller: noteCtrl,
          maxLines: 2,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Reddetme nedeni (opsiyonel)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Reddet',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final note = noteCtrl.text.trim();
    await mod.reviewPendingPost(
      post: post,
      newStatus: 'rejected',
      note: note.isEmpty ? null : note,
    );
  }

  @override
  Widget build(BuildContext context) {
    final mod = context.watch<ModerationProvider>();
    final discover = context.read<DiscoverProvider>();
    final auth = context.watch<AuthProvider>();
    final reviewerUid = auth.currentUser?.uid ?? '';
    final isStandaloneMod = auth.role == AppRoles.moderator;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          centerTitle: false,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Moderatör Paneli',
                style: AppTheme.displaySerif(
                  fontSize: 21,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (isStandaloneMod)
                Text(
                  auth.currentUser?.displayName ?? '',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Yenile',
              onPressed: mod.loadModerationQueues,
              icon: const Icon(Icons.refresh_rounded, size: 20),
            ),
            if (isStandaloneMod)
              IconButton(
                tooltip: 'Çıkış Yap',
                onPressed: () => auth.signOut(),
                icon: const Icon(
                  Icons.logout_rounded,
                  size: 20,
                  color: AppColors.error,
                ),
              ),
          ],
          bottom: TabBar(
            labelColor: AppColors.inkPrimary,
            unselectedLabelColor: AppColors.inkSecondary,
            indicatorColor: AppColors.inkPrimary,
            tabs: [
              Tab(text: 'Onay Kuyruğu (${mod.pendingPosts.length})'),
              Tab(text: 'Şikayetler (${mod.openReports.length})'),
            ],
          ),
        ),
        body: mod.isLoading
            ? const AppLoadingView(message: 'Moderasyon kuyruğu yükleniyor...')
            : TabBarView(
                children: [
                  mod.pendingPosts.isEmpty
                      ? const AppEmptyView(
                          icon: Icons.verified_outlined,
                          title: 'Onay bekleyen gönderi yok',
                          subtitle:
                              'Stil danışmanlarının gönderdiği yeni kombin paylaşımları burada incelenir.',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: mod.pendingPosts.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final post = mod.pendingPosts[index];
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
                                      SizedBox(
                                        width: 64,
                                        height: 64,
                                        child: AppNetworkImage(
                                          imageUrl: post.imageUrl,
                                          borderRadius: 12,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              post.title,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            Text(
                                              'Yazar: ${post.authorName}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelMedium,
                                            ),
                                            if (post.description.isNotEmpty)
                                              Text(
                                                post.description,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () =>
                                              _confirmReject(mod, post),
                                          child: const Text(
                                            'Reddet',
                                            style: TextStyle(
                                              color: AppColors.error,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () async {
                                            final ok =
                                                await mod.reviewPendingPost(
                                              post: post,
                                              newStatus: 'approved',
                                            );
                                            if (ok) await discover.loadAll();
                                          },
                                          child: const Text('Onayla'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                  mod.openReports.isEmpty
                      ? const AppEmptyView(
                          icon: Icons.shield_outlined,
                          title: 'Açık şikayet kaydı yok',
                          subtitle:
                              'Kullanıcıların Keşfet akışından bildirdiği içerikler burada incelenir.',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: mod.openReports.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final rep = mod.openReports[index];
                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceTile,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    rep.postTitle,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Neden: ${rep.reasonLabel}',
                                    style: const TextStyle(
                                      color: AppColors.error,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (rep.details?.isNotEmpty == true)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(rep.details!),
                                    ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () => mod.handleReport(
                                            report: rep,
                                            reviewerUid: reviewerUid,
                                            hidePost: false,
                                          ),
                                          child: const Text('Sorun Yok'),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.error,
                                            foregroundColor:
                                                AppColors.background,
                                          ),
                                          onPressed: () async {
                                            final ok = await mod.handleReport(
                                              report: rep,
                                              reviewerUid: reviewerUid,
                                              hidePost: true,
                                            );
                                            if (ok) await discover.loadAll();
                                          },
                                          child: const Text('Gönderiyi Gizle'),
                                        ),
                                      ),
                                    ],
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
