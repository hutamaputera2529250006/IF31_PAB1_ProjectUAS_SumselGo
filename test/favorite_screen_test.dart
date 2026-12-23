import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:if31_pab1_projectuas_sumselgo/screens/favorite_screen.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/akun_service.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/favorite_service.dart';
import 'package:if31_pab1_projectuas_sumselgo/theme/app_theme.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/destinasi_list_item.dart';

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
  testWidgets('tamu melihat dialog lalu ajakan masuk', (
    WidgetTester tester,
  ) async {
    await siapkan(masuk: false);
    await pasang(tester, const FavoriteScreen());
    expect(find.text('Masuk untuk menyimpan favorit'), findsOneWidget);
    await tester.tap(find.text('Nanti'));
    await tester.pumpAndSettle();
    expect(find.text('Masuk untuk melihat favoritmu'), findsOneWidget);
  });

  testWidgets('tombol Masuk pada dialog membuka halaman masuk', (
    WidgetTester tester,
  ) async {
    await siapkan(masuk: false);
    await pasang(tester, const FavoriteScreen());
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('halaman masuk'), findsOneWidget);
  });

  testWidgets('pengguna tanpa favorit melihat keadaan kosong', (
    WidgetTester tester,
  ) async {
    await siapkan();
    await pasang(tester, const FavoriteScreen());
    expect(find.text('Belum ada favorit'), findsOneWidget);
    expect(find.byType(DestinasiListItem), findsNothing);
  });

  testWidgets('favorit ditampilkan dan bisa dihapus', (
    WidgetTester tester,
  ) async {
    await siapkan();
    await FavoriteService.toggle('gunung-dempo');
    await FavoriteService.toggle('pulau-kemaro');
    await pasang(tester, const FavoriteScreen());
    expect(find.text('2 destinasi tersimpan'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus dari favorit').first);
    await tester.pumpAndSettle();
    expect(find.text('1 destinasi tersimpan'), findsOneWidget);
  });
}
