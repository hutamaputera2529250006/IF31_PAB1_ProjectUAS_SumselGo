import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:if31_pab1_projectuas_sumselgo/main.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/akun_service.dart';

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

Future<void> isi(WidgetTester tester, String label, String nilai) async {
  await tester.enterText(find.widgetWithText(TextFormField, label), nilai);
}

Future<void> bukaProfilTamu(WidgetTester tester) async {
  await siapkan(masuk: false);
  await bukaAplikasi(tester);
  await bukaTab(tester, 'Profil');
}

void main() {
  testWidgets('masuk gagal jika isian kosong', (WidgetTester tester) async {
    await bukaProfilTamu(tester);
    await ketuk(tester, find.byIcon(Icons.login));
    await ketuk(tester, find.byIcon(Icons.login));
    expect(find.text('Email tidak boleh kosong.'), findsOneWidget);
    expect(find.text('Password tidak boleh kosong.'), findsOneWidget);
  });

  testWidgets('masuk gagal lalu berhasil', (WidgetTester tester) async {
    await bukaProfilTamu(tester);
    await ketuk(tester, find.byIcon(Icons.login));

    await isi(tester, 'Email', 'hutama.putera@email.com');
    await isi(tester, 'Password', 'salah');
    await ketuk(tester, find.byIcon(Icons.login));
    expect(find.text('Email atau password salah.'), findsOneWidget);

    await isi(tester, 'Password', 'pab1if31');
    await ketuk(tester, find.byIcon(Icons.login));
    expect(find.text('Hutama Putera'), findsOneWidget);
    expect(await AkunService.isSignedIn(), isTrue);
  });

  testWidgets('daftar gagal jika email terpakai lalu berhasil', (
    WidgetTester tester,
  ) async {
    await bukaProfilTamu(tester);
    await ketuk(tester, find.byIcon(Icons.person_add_alt_1));

    await isi(tester, 'Nama', 'Budi');
    await isi(tester, 'Email', 'hutama.putera@email.com');
    await isi(tester, 'Password', 'Abcdef1!');
    await ketuk(tester, find.byIcon(Icons.person_add_alt_1));
    expect(find.text('Email sudah terdaftar.'), findsOneWidget);

    await isi(tester, 'Email', 'budi@email.com');
    await ketuk(tester, find.byIcon(Icons.person_add_alt_1));
    expect(find.text('Budi'), findsOneWidget);
    expect(find.text('budi@email.com'), findsOneWidget);
  });

  testWidgets('tautan berpindah antara Masuk dan Daftar', (
    WidgetTester tester,
  ) async {
    await bukaProfilTamu(tester);
    await ketuk(tester, find.byIcon(Icons.login));
    await ketuk(tester, find.widgetWithText(TextButton, 'Daftar'));
    expect(find.text('Daftar ke SumselGo'), findsOneWidget);
    await ketuk(tester, find.widgetWithText(TextButton, 'Masuk'));
    expect(find.text('Masuk ke SumselGo'), findsOneWidget);
  });
}
