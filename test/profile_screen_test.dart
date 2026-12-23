import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:if31_pab1_projectuas_sumselgo/main.dart';
import 'package:if31_pab1_projectuas_sumselgo/screens/edit_profile_screen.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/akun_service.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/favorite_service.dart';
import 'package:if31_pab1_projectuas_sumselgo/theme/app_theme.dart';

Future<void> siapkan({bool masuk = true}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  await AkunService.ensureInitialized();
  if (!masuk) await AkunService.signOut();
}

void aturLayar(WidgetTester tester, {double tinggi = 1000}) {
  tester.view.physicalSize = Size(1000, tinggi * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

Future<void> pasang(
  WidgetTester tester,
  Widget layar, {
  double tinggi = 1000,
}) async {
  aturLayar(tester, tinggi: tinggi);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: layar,
      routes: <String, WidgetBuilder>{
        '/signin': (BuildContext context) =>
            const Scaffold(body: Text('halaman masuk')),
      },
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> bukaAplikasi(WidgetTester tester) async {
  aturLayar(tester);
  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
}

Future<void> bukaTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(
      of: find.byType(BottomNavigationBar),
      matching: find.text(label),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> ketuk(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> isi(WidgetTester tester, String label, String nilai) async {
  await tester.enterText(find.widgetWithText(TextFormField, label), nilai);
}

void main() {
  testWidgets('tamu melihat tombol Masuk dan Daftar', (
    WidgetTester tester,
  ) async {
    await siapkan(masuk: false);
    await bukaAplikasi(tester);
    await bukaTab(tester, 'Profil');
    expect(find.text('Selamat datang di SumselGo'), findsOneWidget);
    expect(find.byIcon(Icons.login), findsOneWidget);
    expect(find.byIcon(Icons.person_add_alt_1), findsOneWidget);
    expect(find.text('Keluar'), findsNothing);
  });

  testWidgets('pengguna melihat data dan statistik favorit', (
    WidgetTester tester,
  ) async {
    await siapkan();
    await FavoriteService.toggle('gunung-dempo');
    await bukaAplikasi(tester);
    await bukaTab(tester, 'Profil');
    expect(find.text('Hutama Putera'), findsOneWidget);
    expect(find.text('hutama.putera@email.com'), findsOneWidget);
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey<String>('stat-jumlah-favorit')),
          )
          .data,
      '1',
    );
    expect(find.text('Olahraga dan rekreasi'), findsOneWidget);
  });

  testWidgets('menu favorit membuka tab Favorit', (WidgetTester tester) async {
    await siapkan();
    await bukaAplikasi(tester);
    await bukaTab(tester, 'Profil');
    await ketuk(tester, find.text('Destinasi Favorit Saya'));
    expect(find.text('Belum ada favorit'), findsOneWidget);
  });

  testWidgets('keluar menampilkan profil tamu', (WidgetTester tester) async {
    await siapkan();
    await bukaAplikasi(tester);
    await bukaTab(tester, 'Profil');
    await ketuk(tester, find.text('Keluar'));
    expect(find.text('Selamat datang di SumselGo'), findsOneWidget);
    expect(await AkunService.isSignedIn(), isFalse);
  });

  testWidgets('edit profil menyimpan nama baru', (WidgetTester tester) async {
    await siapkan();
    await bukaAplikasi(tester);
    await bukaTab(tester, 'Profil');
    await ketuk(tester, find.text('Edit Profil'));
    await isi(tester, 'Nama', 'Nama Baru');
    await ketuk(tester, find.text('Simpan'));
    expect(find.text('Profil berhasil diperbarui.'), findsOneWidget);
    expect(find.text('Nama Baru'), findsOneWidget);
  });

  testWidgets('edit profil menolak format email yang salah', (
    WidgetTester tester,
  ) async {
    await siapkan();
    await pasang(tester, const EditProfileScreen());
    await isi(tester, 'Email', 'salah');
    await ketuk(tester, find.text('Simpan'));
    expect(find.text('Format email tidak valid.'), findsOneWidget);
  });

  testWidgets('foto yang terlalu besar ditolak', (WidgetTester tester) async {
    await siapkan();
    await pasang(
      tester,
      EditProfileScreen(imagePicker: (_) async => Uint8List(1000001)),
    );
    await ketuk(tester, find.text('Ubah foto'));
    await tester.tap(find.text('Galeri'));
    await tester.pumpAndSettle();
    expect(find.text('Foto terlalu besar. Pilih foto lain.'), findsOneWidget);
  });
}
