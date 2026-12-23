import 'package:flutter/material.dart';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:logger/logger.dart';

import 'package:if31_pab1_projectuas_sumselgo/models/destinasi.dart';
import 'package:if31_pab1_projectuas_sumselgo/models/fasilitas.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/favorite_service.dart';
import 'package:if31_pab1_projectuas_sumselgo/theme/app_colors.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/pulsing_heart.dart';

final Logger _logger = Logger();

const String _placeholderAsset = 'images/placeholder_image.png';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.destinasi});

  final Destinasi destinasi;

  static const double _tinggiGambar = 260;

  static const double _tinggiTombolAtas = 64;

  static Route<void> route(Destinasi destinasi) {
    return PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 450),
      reverseTransitionDuration: const Duration(milliseconds: 350),
      pageBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
          ) {
            return DetailScreen(destinasi: destinasi);
          },
      transitionsBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget child,
          ) {
            return FadeTransition(
              opacity: animation.drive(CurveTween(curve: Curves.easeOut)),
              child: child,
            );
          },
    );
  }

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  // TODO: 1. Status favorit dan penjaga agar ketukan tidak saling tumpang tindih.
  bool _isFavorite = false;

  bool _isBusy = false;

  // TODO: 5. Bilah latar tombol atas muncul saat isi digulir melewati gambar.
  final ScrollController _scrollController = ScrollController();

  bool _showTopBar = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadFavoriteStatus();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final double topInset = MediaQuery.paddingOf(context).top;
    final double threshold =
        DetailScreen._tinggiGambar - topInset - DetailScreen._tinggiTombolAtas;
    final bool shouldShow = _scrollController.offset > threshold;
    if (shouldShow == _showTopBar) return;
    setState(() {
      _showTopBar = shouldShow;
    });
  }

  Future<void> _loadFavoriteStatus() async {
    try {
      final bool isFavorite = await FavoriteService.isFavorite(
        widget.destinasi.id,
      );
      if (!mounted) return;
      setState(() {
        _isFavorite = isFavorite;
      });
    } catch (error, stackTrace) {
      _logger.e(
        'Gagal membaca status favorit',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _toggleFavorite() async {
    if (_isBusy) return;
    _isBusy = true;
    try {
      final bool? isNowFavorite = await FavoriteService.toggle(
        widget.destinasi.id,
      );
      if (!mounted) return;
      if (isNowFavorite == null) {
        Navigator.pushNamed(context, '/signin');
        return;
      }
      setState(() {
        _isFavorite = isNowFavorite;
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
    // TODO: 1. Gambar utama dengan Hero tetap di belakang isi yang digulir.
    // TODO: 2. Lembar isi tepat di bawah gambar: judul, Tentang, Informasi, Fasilitas, Galeri.
    // TODO: 3. Tombol kembali dan tombol hati melayang di atas gambar.
    // TODO: 4. Bilah bawah dengan tombol Tambah/Hapus dari Favorit.
    // TODO: 5. Bilah latar muncul di belakang tombol atas saat digulir.
    final Destinasi destinasi = widget.destinasi;
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: DetailScreen._tinggiGambar,
            child: Hero(
              tag: destinasi.heroTag,
              createRectTween: (Rect? begin, Rect? end) {
                return RectTween(begin: begin, end: end);
              },
              child: Image.asset(
                destinasi.imageAsset,
                fit: BoxFit.cover,
                errorBuilder:
                    (
                      BuildContext context,
                      Object error,
                      StackTrace? stackTrace,
                    ) {
                      return const ColoredBox(
                        color: AppColors.divider,
                        child: Icon(
                          Icons.landscape,
                          size: 48,
                          color: AppColors.textSecondary,
                        ),
                      );
                    },
              ),
            ),
          ),
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                const SizedBox(height: DetailScreen._tinggiGambar),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DetailTitleCard(destinasi: destinasi),
                      const SizedBox(height: 12),
                      _DetailAbout(description: destinasi.description),
                      const SizedBox(height: 12),
                      _DetailInfo(destinasi: destinasi),
                      const SizedBox(height: 20),
                      _DetailFacilities(facilities: destinasi.facilities),
                      const SizedBox(height: 20),
                      _DetailGallery(
                        imageUrls: destinasi.imageUrls,
                        fallbackAsset: _placeholderAsset,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: AnimatedOpacity(
                key: const ValueKey<String>('detail-top-bar'),
                opacity: _showTopBar ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: Container(
                  height:
                      MediaQuery.paddingOf(context).top +
                      DetailScreen._tinggiTombolAtas,
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    border: Border(
                      bottom: BorderSide(color: AppColors.divider),
                    ),
                  ),
                ),
              ),
            ),
          ),
          _DetailTopButtons(
            isFavorite: _isFavorite,
            onFavoriteTap: _toggleFavorite,
          ),
        ],
      ),
      bottomNavigationBar: _FavoriteBar(
        isFavorite: _isFavorite,
        onPressed: _toggleFavorite,
      ),
    );
  }
}

IconData _starIcon(double rating, int position) {
  if (rating >= position) return Icons.star;
  if (rating >= position - 0.5) return Icons.star_half;
  return Icons.star_border;
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final Widget icon;

  final String tooltip;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.9),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: icon,
      ),
    );
  }
}

class _DetailTopButtons extends StatelessWidget {
  const _DetailTopButtons({
    required this.isFavorite,
    required this.onFavoriteTap,
  });

  final bool isFavorite;

  final VoidCallback onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _CircleIconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
              tooltip: 'Kembali',
              onPressed: () => Navigator.pop(context),
            ),
            // TODO: 1. Tombol hati mengikuti status favorit dan bisa ditekan.
            _CircleIconButton(
              icon: PulsingHeart(
                isFavorite: isFavorite,
                color: isFavorite
                    ? AppColors.primary
                    : AppColors.textPrimary,
              ),
              tooltip: isFavorite ? 'Hapus dari favorit' : 'Tambah ke favorit',
              onPressed: onFavoriteTap,
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailTitleCard extends StatelessWidget {
  const _DetailTitleCard({required this.destinasi});

  final Destinasi destinasi;

  @override
  Widget build(BuildContext context) {
    final double? rating = destinasi.rating;

    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            destinasi.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: destinasi.category.chipColor,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              destinasi.category.label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (rating == null)
            const Text(
              'Belum dinilai',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            )
          else
            Row(
              children: [
                for (int position = 1; position <= 5; position++)
                  Icon(
                    _starIcon(rating, position),
                    size: 20,
                    color: AppColors.rating,
                  ),
                const SizedBox(width: 8),
                Text(
                  rating.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _DetailAbout extends StatefulWidget {
  const _DetailAbout({required this.description});

  final String description;

  @override
  State<_DetailAbout> createState() => _DetailAboutState();
}

class _DetailAboutState extends State<_DetailAbout> {
  static const int _barisPendek = 3;

  static const TextStyle _gayaDeskripsi = TextStyle(
    fontSize: 14,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  bool _isExpanded = false;

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tentang',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final TextPainter painter = TextPainter(
                text: TextSpan(text: widget.description, style: _gayaDeskripsi),
                maxLines: _barisPendek,
                textDirection: TextDirection.ltr,
                textScaler: MediaQuery.textScalerOf(context),
              )..layout(maxWidth: constraints.maxWidth);
              final bool isOverflowing = painter.didExceedMaxLines;
              painter.dispose();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // TODO: 1. Deskripsi berganti antara versi pendek dan penuh
                  // dengan AnimatedCrossFade (warna pudar dan tinggi berubah
                  // halus).
                  AnimatedCrossFade(
                    duration: const Duration(milliseconds: 300),
                    sizeCurve: Curves.easeInOut,
                    alignment: Alignment.topLeft,
                    crossFadeState: _isExpanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    firstChild: SizedBox(
                      width: double.infinity,
                      child: Text(
                        widget.description,
                        style: _gayaDeskripsi,
                        maxLines: _barisPendek,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    secondChild: SizedBox(
                      width: double.infinity,
                      child: Text(widget.description, style: _gayaDeskripsi),
                    ),
                  ),
                  if (isOverflowing)
                    InkWell(
                      onTap: _toggleExpanded,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          _isExpanded ? 'Lebih sedikit' : 'Selengkapnya',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DetailInfo extends StatelessWidget {
  const _DetailInfo({required this.destinasi});

  final Destinasi destinasi;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informasi',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.map_outlined,
            label: 'Kabupaten/kota',
            value: destinasi.location,
          ),
          const Divider(height: 24),
          _InfoRow(
            icon: Icons.location_on_outlined,
            label: 'Alamat',
            value: destinasi.address,
          ),
          const Divider(height: 24),
          _InfoRow(
            icon: Icons.access_time,
            label: 'Jam buka',
            value: destinasi.openingHours,
          ),
          const Divider(height: 24),
          _InfoRow(
            icon: Icons.confirmation_number_outlined,
            label: 'Harga tiket',
            value: destinasi.ticketPrice,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;

  final String label;

  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
            color: AppColors.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 14)),
            ],
          ),
        ),
      ],
    );
  }
}

class _DetailFacilities extends StatelessWidget {
  const _DetailFacilities({required this.facilities});

  final List<Fasilitas> facilities;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fasilitas',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (facilities.isEmpty)
          const Text(
            'Informasi fasilitas belum tersedia',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final Fasilitas item in facilities)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(item.icon, size: 18, color: AppColors.primaryDark),
                      const SizedBox(width: 8),
                      Text(
                        item.label,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _DetailGallery extends StatelessWidget {
  const _DetailGallery({required this.imageUrls, required this.fallbackAsset});

  final List<String> imageUrls;

  final String fallbackAsset;

  void _showFullScreen(BuildContext context, String imageUrl) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog.fullscreen(
          backgroundColor: Colors.black,
          child: Stack(
            children: [
              Positioned.fill(
                child: InteractiveViewer(
                  child: Center(
                    child: CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.contain,
                      placeholder: (BuildContext context, String url) {
                        return const Center(child: CircularProgressIndicator());
                      },
                      errorWidget:
                          (BuildContext context, String url, Object error) {
                            return Image.asset(
                              fallbackAsset,
                              fit: BoxFit.contain,
                            );
                          },
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    tooltip: 'Tutup',
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Galeri',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (imageUrls.isEmpty) ...[
          Container(
            key: const ValueKey<String>('galeri-kosong'),
            width: 124,
            height: 124,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primaryContainer,
                width: 2,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                fallbackAsset,
                fit: BoxFit.cover,
                errorBuilder:
                    (
                      BuildContext context,
                      Object error,
                      StackTrace? stackTrace,
                    ) {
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
          const SizedBox(height: 8),
          const Text(
            'Foto belum tersedia',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ] else ...[
          SizedBox(
            height: 124,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: imageUrls.length,
              itemBuilder: (BuildContext context, int index) {
                final String imageUrl = imageUrls[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => _showFullScreen(context, imageUrl),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primaryContainer,
                          width: 2,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: CachedNetworkImage(
                          imageUrl: imageUrl,
                          width: 120,
                          height: 120,
                          fit: BoxFit.cover,
                          placeholder: (BuildContext context, String url) {
                            return Container(
                              width: 120,
                              height: 120,
                              color: AppColors.primaryContainer,
                            );
                          },
                          errorWidget:
                              (BuildContext context, String url, Object error) {
                                return Image.asset(
                                  fallbackAsset,
                                  width: 120,
                                  height: 120,
                                  fit: BoxFit.cover,
                                );
                              },
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tap untuk memperbesar',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ],
    );
  }
}

class _FavoriteBar extends StatelessWidget {
  const _FavoriteBar({required this.isFavorite, required this.onPressed});

  final bool isFavorite;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            // TODO: 1. Tombol berganti tampilan sesuai status favorit.
            child: isFavorite
                ? OutlinedButton.icon(
                    onPressed: onPressed,
                    icon: const Icon(Icons.favorite),
                    label: const Text('Hapus dari Favorit'),
                  )
                : ElevatedButton.icon(
                    onPressed: onPressed,
                    icon: const Icon(Icons.favorite_border),
                    label: const Text('Tambah ke Favorit'),
                  ),
          ),
        ),
      ),
    );
  }
}