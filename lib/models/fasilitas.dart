import 'package:flutter/material.dart';

enum Fasilitas {
  areaParkir('Area parkir', Icons.local_parking),
  toiletUmum('Toilet umum', Icons.wc),
  spotFoto('Spot foto', Icons.photo_camera),
  kulinerSekitar('Kuliner sekitar', Icons.restaurant);

  const Fasilitas(this.label, this.icon);

  final String label;
  final IconData icon;
}