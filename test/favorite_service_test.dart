import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:if31_pab1_projectuas_sumselgo/services/akun_service.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/favorite_service.dart';

Future<void> siapkan({bool masuk = true}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  await AkunService.ensureInitialized();
  if (!masuk) await AkunService.signOut();
}

void main() {
  group('FavoriteService', () {
    setUp(() async {
      await siapkan();
    });

    test('toggle menambah lalu menghapus favorit', () async {
      expect(await FavoriteService.toggle('gunung-dempo'), isTrue);
      expect(await FavoriteService.isFavorite('gunung-dempo'), isTrue);
      expect(await FavoriteService.toggle('gunung-dempo'), isFalse);
      expect(await FavoriteService.getFavoriteIds(), isEmpty);
    });

    test('tamu tidak bisa menyimpan favorit', () async {
      await AkunService.signOut();
      expect(await FavoriteService.toggle('gunung-dempo'), isNull);
      expect(await FavoriteService.getFavoriteIds(), isEmpty);
    });

    test('favorit dipisahkan per akun', () async {
      await FavoriteService.toggle('gunung-dempo');
      await AkunService.signUp(
        name: 'Budi',
        email: 'budi@email.com',
        password: 'Abcdef1!',
      );
      expect(await FavoriteService.getFavoriteIds(), isEmpty);
    });

    test('favorit tetap ada setelah keluar dan masuk lagi', () async {
      await FavoriteService.toggle('gunung-dempo');
      await AkunService.signOut();
      await AkunService.signIn(
        email: 'hutama.putera@email.com',
        password: 'pab1if31',
      );
      expect(await FavoriteService.getFavoriteIds(), <String>['gunung-dempo']);
    });
  });
}
