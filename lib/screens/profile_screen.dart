import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:logger/logger.dart';

import 'package:if31_pab1_projectuas_sumselgo/data/destinasi_data.dart';
import 'package:if31_pab1_projectuas_sumselgo/models/akun.dart';
import 'package:if31_pab1_projectuas_sumselgo/models/destinasi.dart';
import 'package:if31_pab1_projectuas_sumselgo/models/kategori_destinasi.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/akun_service.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/favorite_service.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/profile_image_service.dart';
import 'package:if31_pab1_projectuas_sumselgo/theme/app_colors.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/profile_avatar.dart';

final Logger _logger = Logger();

const double _statCardHeight = 120;

const double _statOverlap = 24;

const double _statSpacer = _statCardHeight - _statOverlap + 16;

const String _aboutText =
    'Project Pemrograman Aplikasi Bergerak 1 - Semester 3 - IF31 '
    'By Hutama, Darren & Elvica';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.onFavoriteTap});

  final VoidCallback onFavoriteTap;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = true;

  Akun? _account;

  List<Destinasi> _favorites = <Destinasi>[];

  Uint8List? _photo;

  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final bool isSignedIn = await AkunService.isSignedIn();
      final Akun? account = isSignedIn
          ? await AkunService.getCurrentAccount()
          : null;
      List<String> ids = <String>[];
      Uint8List? photo;
      if (account != null) {
        ids = await FavoriteService.getFavoriteIds();
        photo = await ProfileImageService.getImageBytes();
      }
      if (!mounted) return;
      setState(() {
        _account = account;
        _favorites = _toDestinasi(ids);
        _photo = photo;
        _isLoading = false;
      });
    } catch (error, stackTrace) {
      _logger.e(
        'Gagal memuat profil',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<Destinasi> _toDestinasi(List<String> ids) {
    final List<Destinasi> result = <Destinasi>[];
    for (final String id in ids) {
      for (final Destinasi destinasi in destinasiList) {
        if (destinasi.id == id) {
          result.add(destinasi);
          break;
        }
      }
    }
    return result;
  }

  KategoriDestinasi? _topCategory() {
    final Map<KategoriDestinasi, int> counts = <KategoriDestinasi, int>{};
    for (final Destinasi destinasi in _favorites) {
      counts[destinasi.category] = (counts[destinasi.category] ?? 0) + 1;
    }
    KategoriDestinasi? top;
    int topCount = 0;
    for (final MapEntry<KategoriDestinasi, int> entry in counts.entries) {
      if (entry.value > topCount) {
        top = entry.key;
        topCount = entry.value;
      }
    }
    return top;
  }

  Future<void> _openAuth(String routeName) async {
    await Navigator.pushNamed(context, routeName);
    if (!mounted) return;
    await _load();
  }

  Future<void> _openEditProfile() async {
    final Object? result = await Navigator.pushNamed(context, '/editprofile');
    if (!mounted) return;
    await _load();
    if (!mounted) return;
    if (result == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil berhasil diperbarui.')),
      );
    }
  }

  Future<void> _showAboutDialog() {
    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.info_outline, color: AppColors.primary),
          title: const Text('Tentang Aplikasi', textAlign: TextAlign.center),
          content: const Text(_aboutText, textAlign: TextAlign.center),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _signOut() async {
    if (_isBusy) return;
    _isBusy = true;
    try {
      await AkunService.signOut();
      if (!mounted) return;
      await _load();
    } catch (error, stackTrace) {
      _logger.e(
        'Gagal keluar dari akun',
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      _isBusy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final Akun? account = _account;
    if (account == null) {
      return _buildGuest();
    }
    return _buildSignedIn(account);
  }

  Widget _buildGuest() {
    return SingleChildScrollView(
      child: Column(
        children: [
          const _ProfileHeader(
            title: 'Selamat datang di SumselGo',
            subtitle: 'Masuk untuk menyimpan destinasi favoritmu',
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _openAuth('/signin'),
                    icon: const Icon(Icons.login),
                    label: const Text('Masuk'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _openAuth('/signup'),
                    icon: const Icon(Icons.person_add_alt_1),
                    label: const Text('Daftar'),
                  ),
                ),
                const SizedBox(height: 16),
                _MenuCard(
                  children: [
                    _MenuTile(
                      icon: Icons.info_outline,
                      title: 'Tentang Aplikasi',
                      onTap: _showAboutDialog,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignedIn(Akun account) {
    final KategoriDestinasi? top = _topCategory();
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                _ProfileHeader(
                  title: account.name,
                  subtitle: account.email,
                  photo: _photo,
                  showCameraBadge: true,
                  onAvatarTap: _openEditProfile,
                  statCard: _StatCard(
                    count: _favorites.length,
                    categoryLabel: top?.label ?? 'Favorit kosong',
                  ),
                ),
                const SizedBox(height: _statSpacer),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _MenuCard(
                    children: [
                      _MenuTile(
                        icon: Icons.edit_outlined,
                        title: 'Edit Profil',
                        onTap: _openEditProfile,
                      ),
                      _MenuTile(
                        icon: Icons.favorite_border,
                        title: 'Destinasi Favorit Saya',
                        badgeCount: _favorites.length,
                        badgeKey: const ValueKey<String>('badge-favorit'),
                        onTap: widget.onFavoriteTap,
                      ),
                      _MenuTile(
                        icon: Icons.info_outline,
                        title: 'Tentang Aplikasi',
                        onTap: _showAboutDialog,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _signOut,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
              ),
              icon: const Icon(Icons.logout),
              label: const Text('Keluar'),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.title,
    required this.subtitle,
    this.photo,
    this.showCameraBadge = false,
    this.onAvatarTap,
    this.statCard,
  });

  final String title;

  final String subtitle;

  final Uint8List? photo;

  final bool showCameraBadge;

  final VoidCallback? onAvatarTap;

  final Widget? statCard;

  @override
  Widget build(BuildContext context) {
    final Widget? card = statCard;
    final Widget header = Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        card == null ? 24 : _statOverlap + 8,
      ),
      decoration: const BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(32),
        ),
      ),
      child: Column(
        children: [
          ProfileAvatar(
            photo: photo,
            showCameraBadge: showCameraBadge,
            onTap: onAvatarTap,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
    if (card == null) return header;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        header,
        Positioned(
          left: 16,
          right: 16,
          bottom: _statOverlap - _statCardHeight,
          height: _statCardHeight,
          child: card,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.count, required this.categoryLabel});

  final int count;

  final String categoryLabel;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: _StatItem(
                icon: Icons.favorite_border,
                value: '$count',
                valueKey: const ValueKey<String>('stat-jumlah-favorit'),
                valueSize: 24,
                maxLines: 1,
                caption: 'Destinasi favorit',
              ),
            ),
            const VerticalDivider(width: 1, indent: 16, endIndent: 16),
            Expanded(
              child: _StatItem(
                icon: Icons.category,
                value: categoryLabel,
                valueKey: const ValueKey<String>('stat-kategori-favorit'),
                valueSize: 14,
                maxLines: 2,
                caption: 'Kategori favorit',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.icon,
    required this.value,
    required this.valueKey,
    required this.valueSize,
    required this.maxLines,
    required this.caption,
  });

  final IconData icon;

  final String value;

  final Key valueKey;

  final double valueSize;

  final int maxLines;

  final String caption;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 24, color: AppColors.primary),
        const SizedBox(height: 4),
        Text(
          value,
          key: valueKey,
          textAlign: TextAlign.center,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: valueSize,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          caption,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = <Widget>[];
    for (int i = 0; i < children.length; i++) {
      if (i > 0) rows.add(const Divider());
      rows.add(children[i]);
    }
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(children: rows),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.badgeCount = 0,
    this.badgeKey,
  });

  final IconData icon;

  final String title;

  final VoidCallback onTap;

  final int badgeCount;

  final Key? badgeKey;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badgeCount > 0)
            Container(
              key: badgeKey,
              constraints: const BoxConstraints(minWidth: 24),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$badgeCount',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
          if (badgeCount > 0) const SizedBox(width: 8),
          const Icon(Icons.chevron_right, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}