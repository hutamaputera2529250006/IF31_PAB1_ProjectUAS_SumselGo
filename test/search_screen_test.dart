import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:if31_pab1_projectuas_sumselgo/data/destinasi_data.dart';
import 'package:if31_pab1_projectuas_sumselgo/screens/search_screen.dart';
import 'package:if31_pab1_projectuas_sumselgo/theme/app_theme.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/destinasi_list_item.dart';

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

String namaPertama(WidgetTester tester) {
  return tester
      .widget<DestinasiListItem>(find.byType(DestinasiListItem).first)
      .destinasi
      .name;
}

void main() {
  testWidgets('kata kunci menyaring lalu bisa dihapus', (
    WidgetTester tester,
  ) async {
    await pasang(tester, const SearchScreen());
    await tester.enterText(find.byType(TextField), 'air terjun');
    await tester.pumpAndSettle();
    expect(find.text('4 destinasi'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus pencarian'));
    await tester.pumpAndSettle();
    expect(find.text('${destinasiList.length} destinasi'), findsOneWidget);
  });

  testWidgets('kata kunci yang tidak cocok menampilkan keadaan kosong', (
    WidgetTester tester,
  ) async {
    await pasang(tester, const SearchScreen());
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('Destinasi tidak ditemukan'), findsOneWidget);
  });

  testWidgets('hasil bisa diurutkan berdasarkan rating', (
    WidgetTester tester,
  ) async {
    await pasang(tester, const SearchScreen());
    expect(namaPertama(tester), 'Air Terjun Curup Bali');

    await tester.tap(find.text('Urutkan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rating tertinggi'));
    await tester.pumpAndSettle();

    expect(namaPertama(tester), 'Masjid Cheng Ho');
  });
}
