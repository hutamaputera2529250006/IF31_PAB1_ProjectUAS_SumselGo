import 'package:flutter/material.dart';

import 'package:if31_pab1_projectuas_sumselgo/models/destinasi.dart';
import 'package:if31_pab1_projectuas_sumselgo/theme/app_colors.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/pulsing_heart.dart';

class DestinasiCard extends StatelessWidget {
  const DestinasiCard({
    super.key,
    required this.destinasi,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
  });

  final Destinasi destinasi;

  final bool isFavorite;

  final VoidCallback onTap;

  final VoidCallback onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // TODO: 1. Ketuk kartu diteruskan ke pemanggil (membuka detail).
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TODO: 2. Gambar utama dengan Hero, dan ikon hati.
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: destinasi.heroTag,
                    createRectTween: (Rect? begin, Rect? end) {
                      return RectTween(begin: begin, end: end);
                    },
                    child: Image.asset(
                      destinasi.imageAsset,
                      fit: BoxFit.cover,
                      errorBuilder:
                          (
                            BuildContext context,
                            Object error,
                            StackTrace? stackTrace,
                          ) {
                            return const ColoredBox(
                              color: AppColors.divider,
                              child: Icon(
                                Icons.landscape,
                                color: AppColors.textSecondary,
                              ),
                            );
                          },
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: _FavoriteBadge(
                      isFavorite: isFavorite,
                      onTap: onFavoriteTap,
                    ),
                  ),
                  Positioned(
                    left: 8,
                    bottom: 8,
                    child: _RatingBadge(rating: destinasi.rating),
                  ),
                ],
              ),
            ),
            // TODO: 4. Nama, kabupaten/kota, dan kategori destinasi.
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    destinasi.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          destinasi.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: destinasi.category.chipColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        destinasi.category.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteBadge extends StatelessWidget {
  const _FavoriteBadge({required this.isFavorite, required this.onTap});

  final bool isFavorite;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(child: PulsingHeart(isFavorite: isFavorite, size: 20)),
        ),
      ),
    );
  }
}

class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.rating});

  final double? rating;

  @override
  Widget build(BuildContext context) {
    final double? value = rating;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null) ...[
            const Icon(Icons.star, size: 14, color: AppColors.rating),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              value != null ? value.toStringAsFixed(1) : 'Belum dinilai',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
