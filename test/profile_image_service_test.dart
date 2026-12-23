import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:if31_pab1_projectuas_sumselgo/services/akun_service.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/profile_image_service.dart';

Future<void> siapkan({bool masuk = true}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  await AkunService.ensureInitialized();
  if (!masuk) await AkunService.signOut();
}

void main() {
  group('ProfileImageService', () {
    setUp(() async {
      await siapkan();
    });

    test('foto tersimpan dan terbaca kembali', () async {
      final Uint8List foto = Uint8List.fromList(<int>[1, 2, 3]);
      expect(await ProfileImageService.saveImageBytes(foto), isTrue);
      expect(await ProfileImageService.getImageBytes(), foto);
    });

    test('belum ada foto menghasilkan null', () async {
      expect(await ProfileImageService.getImageBytes(), isNull);
    });

    test('tamu tidak bisa menyimpan foto', () async {
      await AkunService.signOut();
      final Uint8List foto = Uint8List.fromList(<int>[1]);
      expect(await ProfileImageService.saveImageBytes(foto), isFalse);
      expect(await ProfileImageService.getImageBytes(), isNull);
    });

    test('data foto yang rusak diabaikan', () async {
      final String id = (await AkunService.getCurrentAccount())!.id;
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(ProfileImageService.keyFor(id), '%%%');
      expect(await ProfileImageService.getImageBytes(), isNull);
    });
  });
}
