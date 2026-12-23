import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:if31_pab1_projectuas_sumselgo/theme/app_colors.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    this.photo,
    this.showCameraBadge = false,
    this.onTap,
  });

  final Uint8List? photo;

  final bool showCameraBadge;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Uint8List? bytes = photo;
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 104,
        height: 104,
        child: Stack(
          children: [
            Positioned(
              left: 4,
              top: 4,
              width: 96,
              height: 96,
              child: ClipOval(
                child: bytes == null
                    ? const _AvatarPlaceholder()
                    : Image.memory(
                        bytes,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (
                              BuildContext context,
                              Object error,
                              StackTrace? stackTrace,
                            ) => const _AvatarPlaceholder(),
                      ),
              ),
            ),
            if (showCameraBadge)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primaryContainer,
                      width: 3,
                    ),
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    size: 16,
                    color: AppColors.surface,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AvatarPlaceholder extends StatelessWidget {
  const _AvatarPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.divider,
      child: Center(
        child: Icon(Icons.person, size: 56, color: AppColors.textSecondary),
      ),
    );
  }
}