import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:if31_pab1_projectuas_sumselgo/models/akun.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/akun_service.dart';

Future<void> siapkan({bool masuk = true}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  await AkunService.ensureInitialized();
  if (!masuk) await AkunService.signOut();
}

void main() {
  group('AkunService', () {
    setUp(() async {
      await siapkan();
    });

    test('akun contoh dibuat dan langsung masuk', () async {
      final Akun? akun = await AkunService.getCurrentAccount();
      expect(await AkunService.isSignedIn(), isTrue);
      expect(akun?.name, 'Hutama Putera');
      expect(akun?.email, 'hutama.putera@email.com');
    });

    test('data akun tersimpan terenkripsi', () async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String mentah = prefs.getString('accounts')!;
      expect(mentah, isNot(contains('Hutama')));
      expect(mentah, isNot(contains('hutama.putera@email.com')));
      expect(mentah, isNot(contains('pab1if31')));
    });

    test('keluar tidak menghapus akun', () async {
      await AkunService.signOut();
      expect(await AkunService.isSignedIn(), isFalse);
      expect(await AkunService.getCurrentAccount(), isNull);
      expect(
        await AkunService.signIn(
          email: 'HUTAMA.PUTERA@email.com',
          password: 'pab1if31',
        ),
        isTrue,
      );
    });

    test('masuk gagal jika email atau password salah', () async {
      await AkunService.signOut();
      expect(
        await AkunService.signIn(
          email: 'hutama.putera@email.com',
          password: 'salah',
        ),
        isFalse,
      );
      expect(
        await AkunService.signIn(email: 'x@email.com', password: 'pab1if31'),
        isFalse,
      );
      expect(await AkunService.isSignedIn(), isFalse);
    });

    test('daftar berhasil membuat akun dan langsung masuk', () async {
      final Akun? akun = await AkunService.signUp(
        name: 'Budi',
        email: 'budi@email.com',
        password: 'Abcdef1!',
      );
      expect(akun?.name, 'Budi');
      expect((await AkunService.getCurrentAccount())?.email, 'budi@email.com');
    });

    test('daftar gagal jika email sudah dipakai', () async {
      final Akun? akun = await AkunService.signUp(
        name: 'Lain',
        email: 'Hutama.Putera@email.com',
        password: 'Abcdef1!',
      );
      expect(akun, isNull);
    });

    test('ubah profil tanpa password baru mempertahankan password', () async {
      expect(
        await AkunService.updateProfile(
          name: 'Nama Baru',
          email: 'baru@email.com',
        ),
        isTrue,
      );
      expect((await AkunService.getCurrentAccount())?.name, 'Nama Baru');
      await AkunService.signOut();
      expect(
        await AkunService.signIn(email: 'baru@email.com', password: 'pab1if31'),
        isTrue,
      );
    });

    test('ubah profil dengan password baru mengganti password', () async {
      await AkunService.updateProfile(
        name: 'Hutama Putera',
        email: 'hutama.putera@email.com',
        newPassword: 'Baru123!',
      );
      await AkunService.signOut();
      expect(
        await AkunService.signIn(
          email: 'hutama.putera@email.com',
          password: 'pab1if31',
        ),
        isFalse,
      );
      expect(
        await AkunService.signIn(
          email: 'hutama.putera@email.com',
          password: 'Baru123!',
        ),
        isTrue,
      );
    });

    test('ubah profil gagal jika belum masuk', () async {
      await AkunService.signOut();
      expect(
        await AkunService.updateProfile(name: 'A', email: 'a@email.com'),
        isFalse,
      );
    });
  });
}
