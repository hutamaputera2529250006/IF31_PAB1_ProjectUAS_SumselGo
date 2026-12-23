import 'package:flutter/material.dart';

import 'package:logger/logger.dart';

import 'package:if31_pab1_projectuas_sumselgo/data/destinasi_data.dart';
import 'package:if31_pab1_projectuas_sumselgo/models/destinasi.dart';
import 'package:if31_pab1_projectuas_sumselgo/screens/detail_screen.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/akun_service.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/favorite_service.dart';
import 'package:if31_pab1_projectuas_sumselgo/theme/app_colors.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/destinasi_list_item.dart';

final Logger _logger = Logger();

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  // TODO: 1. Status memuat, status masuk, dan daftar favorit.
  bool _isLoading = true;

  bool _isSignedIn = false;

  List<Destinasi> _favorites = <Destinasi>[];

  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _load(showGuestDialog: true);
  }

  Future<void> _load({bool showGuestDialog = false}) async {
    try {
      final bool isSignedIn = await AkunService.isSignedIn();
      final List<String> ids = isSignedIn
          ? await FavoriteService.getFavoriteIds()
          : <String>[];
      if (!mounted) return;
      setState(() {
        _isSignedIn = isSignedIn;
        _favorites = _toDestinasi(ids);
        _isLoading = false;
      });
      if (!isSignedIn && showGuestDialog) {
        await _showGuestDialog();
      }
    } catch (error, stackTrace) {
      _logger.e(
        'Gagal memuat favorit',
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

  Future<void> _showGuestDialog() async {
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
    if (goToSignIn == true && mounted) {
      _openSignIn();
    }
  }

  void _openSignIn() {
    Navigator.pushNamed(context, '/signin');
  }

  Future<void> _openDetail(Destinasi destinasi) async {
    await Navigator.push(context, DetailScreen.route(destinasi));
    if (!mounted) return;
    await _load();
  }

  Future<void> _remove(Destinasi destinasi) async {
    if (_isBusy) return;
    _isBusy = true;
    try {
      await FavoriteService.toggle(destinasi.id);
      if (!mounted) return;
      await _load();
    } catch (error, stackTrace) {
      _logger.e(
        'Gagal menghapus favorit',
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
      appBar: AppBar(title: const Text('Favorit')),
      // TODO: 2. Isi layar mengikuti kondisi: memuat, belum masuk, kosong, atau daftar.
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!_isSignedIn) {
      return _EmptyState(
        icon: Icons.favorite_border,
        title: 'Masuk untuk melihat favoritmu',
        message: 'Destinasi favorit tersimpan di akunmu.',
        actionLabel: 'Masuk',
        onAction: _openSignIn,
      );
    }
    if (_favorites.isEmpty) {
      return const _EmptyState(
        icon: Icons.favorite_border,
        title: 'Belum ada favorit',
        message: 'Ketuk ikon hati pada destinasi untuk menyimpannya di sini.',
      );
    }
    // TODO: 3. Keterangan jumlah dan daftar destinasi favorit.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Text(
            '${_favorites.length} destinasi tersimpan',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: _favorites.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(height: 8),
            itemBuilder: (BuildContext context, int index) {
              final Destinasi destinasi = _favorites[index];
              return DestinasiListItem(
                destinasi: destinasi,
                onTap: () => _openDetail(destinasi),
                trailing: IconButton(
                  onPressed: () => _remove(destinasi),
                  tooltip: 'Hapus dari favorit',
                  icon: const Icon(Icons.favorite, color: AppColors.primary),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;

  final String title;

  final String message;

  final String? actionLabel;

  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final String? label = actionLabel;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(
                color: AppColors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            if (label != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(onPressed: onAction, child: Text(label)),
            ],
          ],
        ),
      ),
    );
  }
}