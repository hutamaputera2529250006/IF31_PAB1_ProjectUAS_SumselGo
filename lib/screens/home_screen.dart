import 'package:flutter/material.dart';

import 'package:logger/logger.dart';

import 'package:if31_pab1_projectuas_sumselgo/data/destinasi_data.dart';
import 'package:if31_pab1_projectuas_sumselgo/models/destinasi.dart';
import 'package:if31_pab1_projectuas_sumselgo/models/kategori_destinasi.dart';
import 'package:if31_pab1_projectuas_sumselgo/screens/detail_screen.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/favorite_service.dart';
import 'package:if31_pab1_projectuas_sumselgo/theme/app_colors.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/category_chip.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/destinasi_card.dart';

final Logger _logger = Logger();

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onSearchTap});

  final VoidCallback onSearchTap;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // TODO: 1. Variabel kategori terpilih, id favorit, dan penjaga ketukan.
  KategoriDestinasi? _selectedCategory;

  Set<String> _favoriteIds = <String>{};

  bool _isBusy = false;

  List<Destinasi> get _filteredDestinasi {
    final KategoriDestinasi? selected = _selectedCategory;
    if (selected == null) return destinasiList;
    return destinasiList
        .where((Destinasi item) => item.category == selected)
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    try {
      final List<String> ids = await FavoriteService.getFavoriteIds();
      if (!mounted) return;
      setState(() {
        _favoriteIds = ids.toSet();
      });
    } catch (error, stackTrace) {
      _logger.e(
        'Gagal memuat favorit',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void _selectCategory(KategoriDestinasi? category) {
    setState(() {
      _selectedCategory = category;
    });
  }

  Future<void> _openDetail(Destinasi destinasi) async {
    await Navigator.push(context, DetailScreen.route(destinasi));
    if (!mounted) return;
    await _loadFavorites();
  }

  Future<void> _toggleFavorite(Destinasi destinasi) async {
    if (_isBusy) return;
    _isBusy = true;
    try {
      final bool? isNowFavorite = await FavoriteService.toggle(destinasi.id);
      if (!mounted) return;
      if (isNowFavorite == null) {
        Navigator.pushNamed(context, '/signin');
        return;
      }
      setState(() {
        if (isNowFavorite) {
          _favoriteIds.add(destinasi.id);
        } else {
          _favoriteIds.remove(destinasi.id);
        }
      });
    } catch (error, stackTrace) {
      _logger.e(
        'Gagal mengubah favorit',
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      _isBusy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Destinasi> items = _filteredDestinasi;
    return Scaffold(
      body: Column(
        children: [
          // TODO: 2. Judul aplikasi dan kolom pencarian.
          _HomeHeader(onSearchTap: widget.onSearchTap),
          const SizedBox(height: 12),
          // TODO: 3. Chip kategori yang menyaring daftar.
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: KategoriDestinasi.values.length + 1,
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(width: 8),
              itemBuilder: (BuildContext context, int index) {
                if (index == 0) {
                  return CategoryChip(
                    label: 'Semua',
                    isSelected: _selectedCategory == null,
                    onTap: () => _selectCategory(null),
                  );
                }
                final KategoriDestinasi category =
                    KategoriDestinasi.values[index - 1];
                return CategoryChip(
                  label: category.label,
                  isSelected: _selectedCategory == category,
                  onTap: () => _selectCategory(category),
                );
              },
            ),
          ),
          // TODO: 4. Judul daftar dan jumlah destinasi.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Destinasi wisata',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${items.length} destinasi',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // TODO: 5. GridView dua kolom berisi DestinasiCard dengan ikon hati.
          Expanded(
            child: GridView.builder(
              key: ValueKey<KategoriDestinasi?>(_selectedCategory),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.8,
              ),
              itemCount: items.length,
              itemBuilder: (BuildContext context, int index) {
                final Destinasi destinasi = items[index];
                return DestinasiCard(
                  destinasi: destinasi,
                  isFavorite: _favoriteIds.contains(destinasi.id),
                  onTap: () => _openDetail(destinasi),
                  onFavoriteTap: () => _toggleFavorite(destinasi),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.onSearchTap});

  final VoidCallback onSearchTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.location_on,
                      color: AppColors.surface,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SumselGo',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        Text(
                          'Jelajahi wisata Sumatera Selatan',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Material(
                color: AppColors.surface,
                shape: const StadiumBorder(),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: onSearchTap,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Icon(Icons.search, color: AppColors.textSecondary),
                        SizedBox(width: 12),
                        Text(
                          'Cari destinasi wisata',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
