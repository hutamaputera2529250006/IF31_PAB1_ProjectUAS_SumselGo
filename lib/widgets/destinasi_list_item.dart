import 'package:flutter/material.dart';

import 'package:if31_pab1_projectuas_sumselgo/models/destinasi.dart';
import 'package:if31_pab1_projectuas_sumselgo/screens/detail_screen.dart';
import 'package:if31_pab1_projectuas_sumselgo/theme/app_colors.dart';

class DestinasiListItem extends StatelessWidget {
  const DestinasiListItem({
    super.key,
    required this.destinasi,
    this.onTap,
    this.trailing,
  });

  final Destinasi destinasi;

  final VoidCallback? onTap;

  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final Widget? trailingWidget = trailing;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // TODO: 1. Ketuk item membuka layar detail destinasi.
        onTap:
            onTap ??
            () {
              Navigator.push(context, DetailScreen.route(destinasi));
            },
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              // TODO: 2. Gambar kecil dengan Hero.
              _Thumbnail(destinasi: destinasi),
              const SizedBox(width: 12),
              // TODO: 3. Nama, kabupaten/kota, rating, dan kategori.
              Expanded(child: _Info(destinasi: destinasi)),
              if (trailingWidget != null) ...[
                const SizedBox(width: 8),
                trailingWidget,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.destinasi});

  final Destinasi destinasi;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 96,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Hero(
          tag: destinasi.heroTag,
          createRectTween: (Rect? begin, Rect? end) {
            return RectTween(begin: begin, end: end);
          },
          child: Image.asset(
            destinasi.imageAsset,
            fit: BoxFit.cover,
            errorBuilder:
                (BuildContext context, Object error, StackTrace? stackTrace) {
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
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.destinasi});

  final Destinasi destinasi;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          destinasi.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
        const SizedBox(height: 4),
        _RatingLine(rating: destinasi.rating),
        const SizedBox(height: 6),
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
    );
  }
}

class _RatingLine extends StatelessWidget {
  const _RatingLine({required this.rating});

  final double? rating;

  @override
  Widget build(BuildContext context) {
    final double? value = rating;
    if (value == null) {
      return const Text(
        'Belum dinilai',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
      );
    }
    return Row(
      children: [
        const Icon(Icons.star, size: 14, color: AppColors.rating),
        const SizedBox(width: 4),
        Text(
          value.toStringAsFixed(1),
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}