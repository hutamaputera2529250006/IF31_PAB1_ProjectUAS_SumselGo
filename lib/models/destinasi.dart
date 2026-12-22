import 'package:if31_pab1_projectuas_sumselgo/models/fasilitas.dart';
import 'package:if31_pab1_projectuas_sumselgo/models/kategori_destinasi.dart';

class Destinasi {
  Destinasi({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.location,
    required this.address,
    required this.openingHours,
    required this.ticketPrice,
    required this.facilities,
    required this.rating,
    this.imageAsset = 'images/placeholder_image.png',
    this.imageUrls = const <String>[],
    this.isFavorite = false,
  });

  final String id;
  final String name;
  final KategoriDestinasi category;
  final String description;
  final String location;
  final String address;
  final String openingHours;
  final String ticketPrice;
  final List<Fasilitas> facilities;
  final double? rating;
  final String imageAsset;
  final List<String> imageUrls;
  bool isFavorite;
  String get heroTag => 'destinasi-image-$id';
}