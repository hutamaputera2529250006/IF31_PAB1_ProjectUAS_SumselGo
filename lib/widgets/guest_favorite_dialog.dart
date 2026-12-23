import 'package:flutter/material.dart';

import 'package:if31_pab1_projectuas_sumselgo/theme/app_colors.dart';

Future<void> showGuestFavoriteDialog(BuildContext context) async {
  final bool? goToSignIn = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        icon: const Icon(Icons.favorite, color: AppColors.primary),
        title: const Text(
          'Masuk untuk menyimpan favorit',
          textAlign: TextAlign.center,
        ),
        content: const Text(
          'Kamu perlu masuk terlebih dahulu untuk menambahkan destinasi '
          'ke favorit.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Nanti'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Masuk'),
          ),
        ],
      );
    },
  );
  if (goToSignIn == true && context.mounted) {
    Navigator.pushNamed(context, '/signin');
  }
}
