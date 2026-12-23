import 'package:flutter/material.dart';

import 'package:if31_pab1_projectuas_sumselgo/theme/app_colors.dart';

class TealHeader extends StatelessWidget {
  const TealHeader({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 20, 16, 24),
  });

  final Widget child;

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: const BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: child,
    );
  }
}
