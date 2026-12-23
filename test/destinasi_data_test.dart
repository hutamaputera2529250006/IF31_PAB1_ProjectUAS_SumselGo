import 'package:flutter_test/flutter_test.dart';

import 'package:if31_pab1_projectuas_sumselgo/data/destinasi_data.dart';
import 'package:if31_pab1_projectuas_sumselgo/models/destinasi.dart';

void main() {
  group('Data destinasi', () {
    test('id tidak ada yang sama', () {
      final Set<String> id = destinasiList.map((Destinasi d) => d.id).toSet();
      expect(id.length, destinasiList.length);
    });

    test('isian wajib tidak kosong', () {
      for (final Destinasi d in destinasiList) {
        expect(d.name, isNotEmpty);
        expect(d.location, isNotEmpty);
        expect(d.address, isNotEmpty);
        expect(d.imageAsset, startsWith('images/'));
      }
    });

    test('rating kosong atau antara 0 dan 5', () {
      for (final Destinasi d in destinasiList) {
        if (d.rating != null) {
          expect(d.rating, inInclusiveRange(0, 5));
        }
      }
    });
  });
}
