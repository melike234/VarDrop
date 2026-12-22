// [GÖRSEL KUTUSU] — İnternet görsellerini önbellekli ve hata korumalı gösterir.
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:vardrop/core/theme/app_theme.dart';

/// Whering `#F5F5F5` stüdyo kutusu üzerinde güvenli ağ görseli bileşeni.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.borderRadius = 16,
    this.fallbackIcon = Icons.checkroom_outlined,
  });

  final String imageUrl;
  final BoxFit fit;
  final double borderRadius;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final trimmed = imageUrl.trim();
    if (trimmed.isEmpty) {
      return _buildFallback();
    }

    // Web platformunda CORS kaynaklı CachedNetworkImage sorunlarını önlemek için Image.network kullanılır.
    final Widget imageWidget = kIsWeb
        ? Image.network(
            trimmed,
            fit: fit,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return _buildLoading();
            },
            errorBuilder: (context, error, stackTrace) => _buildFallback(),
          )
        : CachedNetworkImage(
            imageUrl: trimmed,
            fit: fit,
            placeholder: (context, url) => _buildLoading(),
            errorWidget: (context, url, error) => _buildFallback(),
          );

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        color: AppColors.surfaceTile,
        child: imageWidget,
      ),
    );
  }

  Widget _buildLoading() {
    return Container(
      color: AppColors.surfaceTile,
      alignment: Alignment.center,
      child: const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppColors.inkSecondary,
        ),
      ),
    );
  }

  Widget _buildFallback() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceTile,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      alignment: Alignment.center,
      child: Icon(
        fallbackIcon,
        size: 32,
        color: AppColors.inkSecondary,
      ),
    );
  }
}
