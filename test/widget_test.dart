import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:if31_pab1_projectuas_sumselgo/data/destinasi_data.dart';
import 'package:if31_pab1_projectuas_sumselgo/main.dart';
import 'package:if31_pab1_projectuas_sumselgo/models/destinasi.dart';
import 'package:if31_pab1_projectuas_sumselgo/models/kategori_destinasi.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/akun_service.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/favorite_service.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/category_chip.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/destinasi_card.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/destinasi_list_item.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/pulsing_heart.dart';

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

Finder hatiAmpera() {
  return find.descendant(
    of: find.widgetWithText(DestinasiCard, 'Jembatan Ampera'),
    matching: find.byType(PulsingHeart),
  );
}

void main() {
  testWidgets('navigasi bawah berpindah halaman', (WidgetTester tester) async {
    await siapkan();
    await bukaAplikasi(tester);
    expect(find.text('SumselGo'), findsOneWidget);
    await bukaTab(tester, 'Cari');
    expect(find.text('Hasil pencarian'), findsOneWidget);
    await bukaTab(tester, 'Favorit');
    expect(find.text('Belum ada favorit'), findsOneWidget);
    await bukaTab(tester, 'Profil');
    expect(find.text('Hutama Putera'), findsOneWidget);
  });

  testWidgets('kolom cari di Home membuka tab Cari', (
    WidgetTester tester,
  ) async {
    await siapkan();
    await bukaAplikasi(tester);
    await ketuk(tester, find.text('Cari destinasi wisata'));
    expect(find.text('Hasil pencarian'), findsOneWidget);
  });

  testWidgets('chip kategori menyaring daftar di Home', (
    WidgetTester tester,
  ) async {
    await siapkan();
    await bukaAplikasi(tester);
    expect(find.text('${destinasiList.length} destinasi'), findsOneWidget);

    await ketuk(
      tester,
      find.widgetWithText(CategoryChip, 'Ikon daerah dan sejarah'),
    );
    final int jumlah = destinasiList
        .where((Destinasi d) => d.category == KategoriDestinasi.ikonDaerah)
        .length;
    expect(find.text('$jumlah destinasi'), findsOneWidget);
  });

  testWidgets('hasil pencarian membuka halaman detail', (
    WidgetTester tester,
  ) async {
    await siapkan();
    await bukaAplikasi(tester);
    await bukaTab(tester, 'Cari');
    await tester.enterText(find.byType(TextField), 'Danau Cinta');
    await tester.pumpAndSettle();
    await ketuk(tester, find.byType(DestinasiListItem));
    expect(find.text('Informasi'), findsOneWidget);
  });

  testWidgets('pengguna yang masuk bisa menyimpan favorit dari Home', (
    WidgetTester tester,
  ) async {
    await siapkan();
    await bukaAplikasi(tester);
    await ketuk(tester, hatiAmpera());
    expect(await FavoriteService.isFavorite('jembatan-ampera'), isTrue);
  });

  testWidgets('tamu yang menekan hati di Home diarahkan ke Masuk', (
    WidgetTester tester,
  ) async {
    await siapkan(masuk: false);
    await bukaAplikasi(tester);
    await ketuk(tester, hatiAmpera());
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Masuk ke SumselGo'), findsOneWidget);
  });
}
