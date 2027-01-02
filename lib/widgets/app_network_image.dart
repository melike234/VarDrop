// [GÖRSEL KUTUSU] — Yüksek çözünürlüklü, yumuşak geçişli ve shimmer yüklemeli görsel bileşeni.
import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:vardrop/core/theme/app_theme.dart';

/// Yüksek kaliteli (`FilterQuality.high`) ve yumuşak shimmer yüklemeli güvenli ağ görseli.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.borderRadius = 12,
    this.fallbackIcon = Icons.checkroom_outlined,
    this.backgroundColor = AppColors.surfaceCard,
  });

  /// Base64 data URI görselleri için bellek içi decode önbelleği (rebuild'lerde titremeyi önler).
  static final Map<String, Uint8List> _decodedDataUriCache = {};

  final String imageUrl;
  final BoxFit fit;
  final double borderRadius;
  final IconData fallbackIcon;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final trimmed = imageUrl.trim();
    if (trimmed.isEmpty) {
      return _buildFallback();
    }

    final Widget imageWidget = trimmed.startsWith('data:image/')
        ? _buildDataUriImage(trimmed)
        : trimmed.startsWith('assets/')
            ? Image.asset(
                trimmed,
                fit: fit,
                gaplessPlayback: true,
                filterQuality: FilterQuality.high,
                isAntiAlias: true,
                errorBuilder: (context, error, stackTrace) => _buildFallback(),
              )
            : kIsWeb
                ? Image.network(
                    trimmed,
                    fit: fit,
                    filterQuality: FilterQuality.high,
                    isAntiAlias: true,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return const _CalmShimmerBox();
                    },
                    errorBuilder: (context, error, stackTrace) =>
                        _buildFallback(),
                  )
                : CachedNetworkImage(
                    imageUrl: trimmed,
                    fit: fit,
                    filterQuality: FilterQuality.high,
                    fadeInDuration: const Duration(milliseconds: 220),
                    fadeOutDuration: const Duration(milliseconds: 120),
                    placeholder: (context, url) => const _CalmShimmerBox(),
                    errorWidget: (context, url, error) => _buildFallback(),
                  );

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        color: backgroundColor,
        child: imageWidget,
      ),
    );
  }

  Widget _buildDataUriImage(String dataUri) {
    try {
      var bytes = _decodedDataUriCache[dataUri];
      if (bytes == null) {
        final commaIdx = dataUri.indexOf(',');
        if (commaIdx == -1) return _buildFallback();
        bytes = base64Decode(dataUri.substring(commaIdx + 1));
        if (_decodedDataUriCache.length >= 80) {
          _decodedDataUriCache.remove(_decodedDataUriCache.keys.first);
        }
        _decodedDataUriCache[dataUri] = bytes;
      }
      return Image.memory(
        bytes,
        fit: fit,
        gaplessPlayback: true,
        filterQuality: FilterQuality.high,
        isAntiAlias: true,
        errorBuilder: (context, error, stackTrace) => _buildFallback(),
      );
    } catch (_) {
      return _buildFallback();
    }
  }

  Widget _buildFallback() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      alignment: Alignment.center,
      child: Icon(
        fallbackIcon,
        size: 28,
        color: AppColors.inkSecondary,
      ),
    );
  }
}

/// Dönen gri çember yerine göz yormayan yumuşak krem nefes alan iskelet yükleyici.
class _CalmShimmerBox extends StatefulWidget {
  const _CalmShimmerBox();

  @override
  State<_CalmShimmerBox> createState() => _CalmShimmerBoxState();
}

class _CalmShimmerBoxState extends State<_CalmShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final color = Color.lerp(
          AppColors.surfaceWarm,
          const Color(0xFFE4E4E4),
          _controller.value,
        );
        return Container(color: color);
      },
    );
  }
}
