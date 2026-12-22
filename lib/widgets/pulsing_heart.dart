import 'package:flutter/material.dart';

import 'package:if31_pab1_projectuas_sumselgo/theme/app_colors.dart';

class PulsingHeart extends StatefulWidget {
  const PulsingHeart({
    super.key,
    required this.isFavorite,
    this.size = 24,
    this.color = AppColors.primary,
  });

  final bool isFavorite;

  final double size;

  final Color color;

  @override
  State<PulsingHeart> createState() => _PulsingHeartState();
}

class _PulsingHeartState extends State<PulsingHeart>
    with SingleTickerProviderStateMixin {
  static const double _skalaPuncak = 1.35;

  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    // TODO: 1. Membuat AnimationController dengan durasi singkat.
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    // TODO: 2. Tween skala dari ukuran normal ke ukuran puncak.
    _scale = Tween<double>(begin: 1.0, end: _skalaPuncak).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    // TODO: 3. Setelah membesar, ikon dikembalikan ke ukuran semula.
    _controller.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        _controller.reverse();
      }
    });
  }

  @override
  void didUpdateWidget(PulsingHeart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isFavorite && widget.isFavorite) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    // TODO: 4. Controller dibuang agar tidak ada kebocoran.
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scale,
      builder: (BuildContext context, Widget? child) {
        return Transform.scale(
          key: const ValueKey<String>('pulsing-heart-scale'),
          scale: _scale.value,
          child: child,
        );
      },
      child: Icon(
        widget.isFavorite ? Icons.favorite : Icons.favorite_border,
        size: widget.size,
        color: widget.color,
      ),
    );
  }
}