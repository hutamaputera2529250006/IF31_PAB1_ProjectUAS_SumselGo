import 'dart:convert';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:if31_pab1_projectuas_sumselgo/models/akun.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/akun_service.dart';

final Logger _logger = Logger();

const String _imageKeyPrefix = 'profileImage_';

const double _maxImageSide = 512;

const int _imageQuality = 80;

typedef PhotoPicker = Future<Uint8List?> Function(ImageSource source);

class ProfileImageService {
  const ProfileImageService._();

  static String keyFor(String accountId) => '$_imageKeyPrefix$accountId';

  static Future<Uint8List?> pickImage(ImageSource source) async {
    final XFile? file = await ImagePicker().pickImage(
      source: source,
      maxWidth: _maxImageSide,
      maxHeight: _maxImageSide,
      imageQuality: _imageQuality,
    );
    if (file == null) return null;
    return file.readAsBytes();
  }

  static Future<bool> saveImageBytes(Uint8List bytes) async {
    final Akun? account = await AkunService.getCurrentAccount();
    if (account == null) return false;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyFor(account.id), base64Encode(bytes));
    return true;
  }

  static Future<Uint8List?> getImageBytes() async {
    final Akun? account = await AkunService.getCurrentAccount();
    if (account == null) return null;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? encoded = prefs.getString(keyFor(account.id));
    if (encoded == null || encoded.isEmpty) return null;
    try {
      return base64Decode(encoded);
    } on FormatException catch (error, stackTrace) {
      _logger.w(
        'Data foto profil rusak dan diabaikan',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }
}