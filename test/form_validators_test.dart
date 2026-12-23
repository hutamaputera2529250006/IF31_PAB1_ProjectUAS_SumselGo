import 'package:flutter_test/flutter_test.dart';

import 'package:if31_pab1_projectuas_sumselgo/services/form_validators.dart';

void main() {
  group('FormValidators', () {
    test('isian kosong ditolak', () {
      expect(FormValidators.notEmpty(null, 'Nama'), 'Nama tidak boleh kosong.');
      expect(FormValidators.notEmpty('  ', 'Nama'), 'Nama tidak boleh kosong.');
      expect(FormValidators.notEmpty('Budi', 'Nama'), isNull);
    });

    test('email diperiksa formatnya', () {
      expect(FormValidators.email(''), 'Email tidak boleh kosong.');
      expect(FormValidators.email('budi'), 'Format email tidak valid.');
      expect(FormValidators.email('budi@email'), 'Format email tidak valid.');
      expect(FormValidators.email(' budi@email.com '), isNull);
    });

    test('password lemah ditolak', () {
      expect(FormValidators.password(null), 'Password tidak boleh kosong.');
      for (final String lemah in <String>[
        'Ab1!',
        'abcdefg1!',
        'ABCDEFG1!',
        'Abcdefgh!',
        'Abcdefgh1',
      ]) {
        expect(FormValidators.password(lemah), FormValidators.passwordRule);
      }
    });

    test('password kuat diterima', () {
      expect(FormValidators.password('Abcdef1!'), isNull);
    });
  });
}
