import 'package:flutter/material.dart';

import 'package:if31_pab1_projectuas_sumselgo/models/kategori_destinasi.dart';
import 'package:if31_pab1_projectuas_sumselgo/theme/app_colors.dart';

class CategoryBadge extends StatelessWidget {
  const CategoryBadge({
    super.key,
    required this.category,
    this.expand = false,
  });

  final KategoriDestinasi category;

  final bool expand;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: expand ? double.infinity : null,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: category.chipColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        category.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
      ),
    );
  }
}
