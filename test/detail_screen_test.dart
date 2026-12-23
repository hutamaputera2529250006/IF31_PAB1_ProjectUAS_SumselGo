import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:if31_pab1_projectuas_sumselgo/models/destinasi.dart';
import 'package:if31_pab1_projectuas_sumselgo/models/fasilitas.dart';
import 'package:if31_pab1_projectuas_sumselgo/models/kategori_destinasi.dart';
import 'package:if31_pab1_projectuas_sumselgo/screens/detail_screen.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/akun_service.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/favorite_service.dart';
import 'package:if31_pab1_projectuas_sumselgo/theme/app_theme.dart';

final Destinasi contoh = Destinasi(
  id: 'contoh',
  name: 'Destinasi Contoh',
  category: KategoriDestinasi.alamTaman,
  description: 'Deskripsi singkat.',
  location: 'Lahat',
  address: 'Jalan Contoh No. 1',
  openingHours: 'Buka 24 jam',
  ticketPrice: 'Gratis',
  facilities: const <Fasilitas>[Fasilitas.areaParkir, Fasilitas.spotFoto],
  rating: null,
);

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

void main() {
  testWidgets('menampilkan informasi destinasi', (WidgetTester tester) async {
    await siapkan();
    await pasang(tester, DetailScreen(destinasi: contoh));
    for (final String teks in <String>[
      'Destinasi Contoh',
      'Alam dan taman',
      'Belum dinilai',
      'Kabupaten/kota',
      'Lahat',
      'Alamat',
      'Jalan Contoh No. 1',
      'Buka 24 jam',
      'Gratis',
      'Area parkir',
      'Spot foto',
      'Foto belum tersedia',
    ]) {
      expect(find.text(teks), findsOneWidget);
    }
  });

  testWidgets('pengguna yang masuk bisa menambah dan menghapus favorit', (
    WidgetTester tester,
  ) async {
    await siapkan();
    await pasang(tester, DetailScreen(destinasi: contoh));

    await tester.tap(find.text('Tambah ke Favorit'));
    await tester.pumpAndSettle();
    expect(await FavoriteService.isFavorite('contoh'), isTrue);

    await tester.tap(find.text('Hapus dari Favorit'));
    await tester.pumpAndSettle();
    expect(await FavoriteService.isFavorite('contoh'), isFalse);
  });

  testWidgets('tamu langsung diarahkan ke halaman masuk', (
    WidgetTester tester,
  ) async {
    await siapkan(masuk: false);
    await pasang(tester, DetailScreen(destinasi: contoh));
    await tester.tap(find.text('Tambah ke Favorit'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('halaman masuk'), findsOneWidget);
  });

  testWidgets('bilah atas muncul setelah digulir', (WidgetTester tester) async {
    await siapkan();
    await pasang(tester, DetailScreen(destinasi: contoh), tinggi: 600);
    final Finder bilah = find.byKey(const ValueKey<String>('detail-top-bar'));
    expect(tester.widget<AnimatedOpacity>(bilah).opacity, 0);

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedOpacity>(bilah).opacity, 1);
  });
}
