// [MODERATÖR PANELİ EKRANI] — Onay bekleyen gönderileri ve şikayetleri yönetme.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/constants/app_roles.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/widgets/app_empty_view.dart';
import 'package:vardrop/widgets/app_loading_view.dart';
import 'package:vardrop/widgets/app_network_image.dart';
import 'package:vardrop/models/content_report_model.dart';
import 'package:vardrop/models/discover_models.dart';
import 'package:vardrop/providers/auth_provider.dart';
import 'package:vardrop/providers/discover_provider.dart';
import 'package:vardrop/providers/moderation_provider.dart';

/// Ekran 15 — Moderatör Paneli (`moderator` ve `admin` erişimli).
class ModeratorPanelScreen extends StatefulWidget {
  const ModeratorPanelScreen({super.key, this.initialTab = 0});

  final int initialTab;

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

  void _showPostPreview(
    BuildContext context,
    DiscoverPostModel post, {
    ContentReportModel? report,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
              const SizedBox(height: 16),
              AspectRatio(
                aspectRatio: 4 / 5,
                child: AppNetworkImage(
                  imageUrl: post.imageUrl,
                  borderRadius: 12,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                post.title,
                style: AppTheme.displaySerif(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Paylaşan: ${post.authorName}',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.inkSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (post.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  post.description,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.45,
                    color: AppColors.inkPrimary,
                  ),
                ),
              ],
              if (report != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.errorSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Şikayet Nedeni: ${report.reasonLabel}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.error,
                        ),
                      ),
                      if (report.details?.isNotEmpty == true) ...[
                        const SizedBox(height: 4),
                        Text(
                          report.details!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.inkPrimary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Kapat'),
              ),
            ],
          ),
        ),
      ),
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
      initialIndex: widget.initialTab.clamp(0, 1),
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
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.borderHairline,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  InkWell(
                                    borderRadius: BorderRadius.circular(10),
                                    onTap: () =>
                                        _showPostPreview(context, post),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          width: 72,
                                          height: 90,
                                          child: AppNetworkImage(
                                            imageUrl: post.imageUrl,
                                            borderRadius: 10,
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
                                                  fontSize: 14.5,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                'Paylaşan: ${post.authorName}',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelMedium,
                                              ),
                                              if (post.description.isNotEmpty) ...[
                                                const SizedBox(height: 6),
                                                Text(
                                                  post.description,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 12.5,
                                                    color:
                                                        AppColors.inkSecondary,
                                                  ),
                                                ),
                                              ],
                                              const SizedBox(height: 6),
                                              const Text(
                                                'Görseli büyüt ›',
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.inkPrimary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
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
                                            if (ok) {
                                              await discover.loadAll();
                                              if (context.mounted) {
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      'Gönderi onaylandı ve Keşfet akışında yayınlandı.',
                                                    ),
                                                  ),
                                                );
                                              }
                                            }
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
                            final post = mod.postForReport(rep.postId);

                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.borderHairline,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  InkWell(
                                    borderRadius: BorderRadius.circular(10),
                                    onTap: post != null
                                        ? () => _showPostPreview(
                                              context,
                                              post,
                                              report: rep,
                                            )
                                        : null,
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          width: 72,
                                          height: 90,
                                          child: AppNetworkImage(
                                            imageUrl: post?.imageUrl ?? '',
                                            borderRadius: 10,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                post?.title ?? rep.postTitle,
                                                style: const TextStyle(
                                                  fontSize: 14.5,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              if (post != null) ...[
                                                const SizedBox(height: 2),
                                                Text(
                                                  'Paylaşan: ${post.authorName}',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelMedium,
                                                ),
                                              ],
                                              const SizedBox(height: 6),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 3,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: AppColors.errorSoft,
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  rep.reasonLabel,
                                                  style: const TextStyle(
                                                    color: AppColors.error,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                              if (rep.details?.isNotEmpty ==
                                                  true) ...[
                                                const SizedBox(height: 6),
                                                Text(
                                                  rep.details!,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 12.5,
                                                    color:
                                                        AppColors.inkSecondary,
                                                  ),
                                                ),
                                              ],
                                              if (post != null) ...[
                                                const SizedBox(height: 6),
                                                const Text(
                                                  'Gönderiyi incele ›',
                                                  style: TextStyle(
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w600,
                                                    color: AppColors.inkPrimary,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () async {
                                            final ok = await mod.handleReport(
                                              report: rep,
                                              reviewerUid: reviewerUid,
                                              hidePost: false,
                                            );
                                            if (ok && context.mounted) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'Şikayet reddedildi, gönderi yayında kaldı.',
                                                  ),
                                                ),
                                              );
                                            }
                                          },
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
                                            if (ok) {
                                              await discover.loadAll();
                                              if (context.mounted) {
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      'Gönderi Keşfet akışından gizlendi.',
                                                    ),
                                                  ),
                                                );
                                              }
                                            }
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
