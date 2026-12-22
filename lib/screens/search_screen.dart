import 'package:flutter/material.dart';

import 'package:if31_pab1_projectuas_sumselgo/data/destinasi_data.dart';
import 'package:if31_pab1_projectuas_sumselgo/models/destinasi.dart';
import 'package:if31_pab1_projectuas_sumselgo/models/kategori_destinasi.dart';
import 'package:if31_pab1_projectuas_sumselgo/theme/app_colors.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/category_chip.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/destinasi_list_item.dart';

enum _SortOrder {
  nameAsc('Nama (A-Z)', 'Urut abjad dari A sampai Z.'),

  ratingDesc('Rating tertinggi', 'Destinasi yang belum dinilai berada di bawah.');

  const _SortOrder(this.label, this.hint);

  final String label;

  final String hint;
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  // TODO: 1. Variabel kata kunci, kategori, dan urutan.
  final TextEditingController _searchController = TextEditingController();

  String _query = '';

  KategoriDestinasi? _selectedCategory;

  _SortOrder _sortOrder = _SortOrder.nameAsc;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Destinasi> get _results {
    final String keyword = _query.trim().toLowerCase();
    final KategoriDestinasi? selected = _selectedCategory;
    final List<Destinasi> results = destinasiList.where((Destinasi item) {
      final bool matchCategory = selected == null || item.category == selected;
      final bool matchKeyword =
          keyword.isEmpty ||
          item.name.toLowerCase().contains(keyword) ||
          item.location.toLowerCase().contains(keyword);
      return matchCategory && matchKeyword;
    }).toList();
    results.sort(_compareBySortOrder);
    return results;
  }

  int _compareBySortOrder(Destinasi a, Destinasi b) {
    final int byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
    if (_sortOrder == _SortOrder.nameAsc) return byName;
    final double? ratingA = a.rating;
    final double? ratingB = b.rating;
    if (ratingA == null && ratingB == null) return byName;
    if (ratingA == null) return 1;
    if (ratingB == null) return -1;
    final int byRating = ratingB.compareTo(ratingA);
    return byRating != 0 ? byRating : byName;
  }

  void _onQueryChanged(String value) {
    setState(() {
      _query = value;
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _query = '';
    });
  }

  void _selectCategory(KategoriDestinasi? category) {
    setState(() {
      _selectedCategory = category;
    });
  }

  void _selectSortOrder(_SortOrder order) {
    setState(() {
      _sortOrder = order;
    });
  }

  void _showSortSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text(
                  'Urutkan',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              RadioGroup<_SortOrder>(
                groupValue: _sortOrder,
                onChanged: (_SortOrder? value) {
                  if (value == null) return;
                  _selectSortOrder(value);
                  Navigator.pop(sheetContext);
                },
                child: Column(
                  children: [
                    for (final _SortOrder order in _SortOrder.values)
                      RadioListTile<_SortOrder>(
                        value: order,
                        title: Text(order.label),
                        subtitle: Text(order.hint),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Destinasi> results = _results;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // TODO: 2. Kolom pencarian dengan tombol hapus.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: _SearchField(
                controller: _searchController,
                hasText: _query.isNotEmpty,
                onChanged: _onQueryChanged,
                onClear: _clearSearch,
              ),
            ),
            // TODO: 3. Chip kategori yang menyaring hasil.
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
            // TODO: 4. Judul hasil, jumlah hasil, dan tombol Urutkan.
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Hasil pencarian',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${results.length} destinasi',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _showSortSheet,
                    iconAlignment: IconAlignment.end,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.swap_vert, size: 18),
                    label: const Text('Urutkan'),
                  ),
                ],
              ),
            ),
            // TODO: 5. ListView hasil atau keadaan kosong.
            Expanded(
              child: results.isEmpty
                  ? const _EmptyResult()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      itemCount: results.length,
                      separatorBuilder: (BuildContext context, int index) =>
                          const SizedBox(height: 8),
                      itemBuilder: (BuildContext context, int index) {
                        return DestinasiListItem(destinasi: results[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.hasText,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;

  final bool hasText;

  final ValueChanged<String> onChanged;

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Cari destinasi wisata',
        hintStyle: const TextStyle(color: AppColors.textSecondary),
        prefixIcon: const Icon(Icons.search),
        suffixIcon: hasText
            ? IconButton(
                onPressed: onClear,
                tooltip: 'Hapus pencarian',
                icon: const Icon(Icons.close),
              )
            : null,
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: _fieldBorder(AppColors.divider, 1),
        enabledBorder: _fieldBorder(AppColors.divider, 1),
        focusedBorder: _fieldBorder(AppColors.primary, 2),
      ),
    );
  }
}

OutlineInputBorder _fieldBorder(Color color, double width) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: BorderSide(color: color, width: width),
  );
}

class _EmptyResult extends StatelessWidget {
  const _EmptyResult();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 48, color: AppColors.textSecondary),
            SizedBox(height: 12),
            Text(
              'Destinasi tidak ditemukan',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4),
            Text(
              'Coba kata kunci atau kategori lain.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}