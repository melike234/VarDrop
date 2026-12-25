// [BEĞENDİKLERİM EKRANI] — Keşfet akışında beğenilen kombinlerin sade 2 sütunlu galerisi.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_empty_view.dart';
import 'package:vardrop/core/widgets/app_network_image.dart';
import 'package:vardrop/features/discover/models/discover_models.dart';
import 'package:vardrop/features/discover/presentation/widgets/outfit_breakdown_sheet.dart';
import 'package:vardrop/features/discover/providers/discover_provider.dart';

/// Ekran 11 — Keşfet > Beğendiklerim (sade 2 sütunlu galeri ve tek tıkla önizleme).
class CollectionsScreen extends StatelessWidget {
  const CollectionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final discover = context.watch<DiscoverProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Beğendiklerim (${discover.likes.length})'),
      ),
      body: discover.likes.isEmpty
          ? const AppEmptyView(
              icon: Icons.favorite_border_rounded,
              title: 'Henüz beğendiğin bir kombin yok',
              subtitle:
                  'Keşfet akışında beğendiğin kombinler burada tek listede toplanır.',
            )
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
              itemCount: discover.likes.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 12,
                childAspectRatio: 0.82,
              ),
              itemBuilder: (context, index) {
                final like = discover.likes[index];
                DiscoverPostModel? livePost;
                for (final p in discover.posts) {
                  if (p.id == like.postId) {
                    livePost = p;
                    break;
                  }
                }
                final thumbUrl = livePost?.imageUrl ?? like.postImageUrl;
                final title = livePost?.title ?? like.postTitle;

                return GestureDetector(
                  onTap: () => _openPostPreview(
                    context,
                    postId: like.postId,
                    fallbackTitle: title,
                    fallbackImageUrl: thumbUrl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: SizedBox(
                          width: double.infinity,
                          child: AppNetworkImage(
                            imageUrl: thumbUrl,
                            fit: BoxFit.contain,
                            borderRadius: 16,
                            backgroundColor: AppColors.surfaceTile,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

void _openPostPreview(
  BuildContext context, {
  required String postId,
  required String fallbackTitle,
  required String fallbackImageUrl,
}) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (ctx) {
      final discover = ctx.watch<DiscoverProvider>();
      DiscoverPostModel? post;
      for (final p in discover.posts) {
        if (p.id == postId) {
          post = p;
          break;
        }
      }
      final title = post?.title ?? fallbackTitle;
      final imageUrl = post?.imageUrl ?? fallbackImageUrl;
      final description = post?.description ?? '';
      final liked = discover.isLiked(postId);
      final hasBreakdown = post != null && discover.hasBreakdown(post.id);

      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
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
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(ctx).textTheme.titleMedium,
                        ),
                        if (post != null)
                          Text(
                            post.authorHandle,
                            style: Theme.of(ctx).textTheme.labelMedium,
                          ),
                      ],
                    ),
                  ),
                  if (post != null)
                    IconButton(
                      tooltip: liked ? 'Beğeniyi Kaldır' : 'Beğen',
                      onPressed: () async {
                        await discover.toggleLike(post!);
                      },
                      icon: Icon(
                        liked
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 22,
                        color: liked ? AppColors.like : AppColors.inkPrimary,
                      ),
                    ),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              AspectRatio(
                aspectRatio: 0.92,
                child: AppNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.contain,
                  borderRadius: 16,
                  backgroundColor: AppColors.surfaceTile,
                ),
              ),
              if (description.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  description,
                  style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                        color: AppColors.inkSecondary,
                      ),
                ),
              ],
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  if (hasBreakdown && post != null) {
                    showModalBottomSheet<void>(
                      context: context,
                      useRootNavigator: true,
                      isScrollControlled: true,
                      backgroundColor: AppColors.background,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                      ),
                      builder: (_) => OutfitBreakdownSheet(post: post!),
                    );
                  } else {
                    final uri = Uri.parse(
                      'https://www.google.com/search?q=${Uri.encodeComponent(title)}',
                    );
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
                icon: const Icon(Icons.search_rounded, size: 18),
                label: const Text('Parçayı Ara'),
              ),
            ],
          ),
        ),
      );
    },
  );
}
