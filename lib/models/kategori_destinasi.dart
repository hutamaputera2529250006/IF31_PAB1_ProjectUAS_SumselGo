import 'package:flutter/material.dart';
import 'package:if31_pab1_projectuas_sumselgo/theme/app_colors.dart';

enum KategoriDestinasi {
  ikonDaerah('Ikon daerah dan sejarah', AppColors.chipIkonDaerah),
  situsSriwijaya('Situs Sriwijaya', AppColors.chipSitusSriwijaya),
  religiBudaya('Religi dan budaya', AppColors.chipReligiBudaya),
  alamTaman('Alam dan taman', AppColors.chipAlamTaman),
  olahragaRekreasi('Olahraga dan rekreasi', AppColors.chipOlahragaRekreasi);

  const KategoriDestinasi(this.label, this.chipColor);
  final String label;
  final Color chipColor;
}