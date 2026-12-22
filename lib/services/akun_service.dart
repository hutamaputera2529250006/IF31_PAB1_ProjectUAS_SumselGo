import 'dart:convert';
import 'dart:math';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:if31_pab1_projectuas_sumselgo/models/akun.dart';

final Logger _logger = Logger();

const String _signedInKey = 'isSignedIn';

const String _currentIdKey = 'currentAccountId';

const String _accountsKey = 'accounts';

const String _aesKeyKey = 'key';

const String _aesIvKey = 'iv';

const String _sampleName = 'Hutama Putera';

const String _sampleEmail = 'hutama.putera@email.com';

const String _samplePassword = 'pab1if31';

class AkunService {
  const AkunService._();

  static Future<void> ensureInitialized() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      if (prefs.containsKey(_accountsKey)) return;
      final _AesCipher cipher = await _AesCipher.load(prefs);
      final _StoredAccount sample = _StoredAccount(
        id: _newId(),
        encryptedName: cipher.encryptText(_sampleName),
        encryptedEmail: cipher.encryptText(_sampleEmail),
        encryptedPassword: cipher.encryptText(_samplePassword),
      );
      await _writeAll(prefs, [sample]);
      await _markSignedIn(prefs, sample.id);
    } catch (error, stackTrace) {
      _logger.e(
        'Gagal menyiapkan akun contoh',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  static Future<bool> isSignedIn() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_signedInKey) ?? false;
  }

  static Future<Akun?> getCurrentAccount() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(_signedInKey) ?? false)) return null;
    final String? id = prefs.getString(_currentIdKey);
    if (id == null) return null;
    final _AesCipher cipher = await _AesCipher.load(prefs);
    for (final _StoredAccount stored in _readAll(prefs)) {
      if (stored.id == id) return _toAkun(stored, cipher);
    }
    return null;
  }

  static Future<Akun?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final _AesCipher cipher = await _AesCipher.load(prefs);
    final List<_StoredAccount> all = _readAll(prefs);
    if (_findByEmail(all, cipher, email) != null) return null;
    final _StoredAccount stored = _StoredAccount(
      id: _newId(),
      encryptedName: cipher.encryptText(name.trim()),
      encryptedEmail: cipher.encryptText(email.trim()),
      encryptedPassword: cipher.encryptText(password),
    );
    await _writeAll(prefs, [...all, stored]);
    await _markSignedIn(prefs, stored.id);
    return _toAkun(stored, cipher);
  }

  static Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final _AesCipher cipher = await _AesCipher.load(prefs);
    final _StoredAccount? found = _findByEmail(
      _readAll(prefs),
      cipher,
      email,
    );
    if (found == null) return false;
    if (cipher.decryptText(found.encryptedPassword) != password) return false;
    await _markSignedIn(prefs, found.id);
    return true;
  }

  static Future<void> signOut() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_signedInKey, false);
    await prefs.remove(_currentIdKey);
  }

  static Future<bool> updateProfile({
    required String name,
    required String email,
    String? newPassword,
  }) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(_signedInKey) ?? false)) return false;
    final String? id = prefs.getString(_currentIdKey);
    if (id == null) return false;
    final _AesCipher cipher = await _AesCipher.load(prefs);
    final List<_StoredAccount> all = _readAll(prefs);
    final int index = all.indexWhere((_StoredAccount item) => item.id == id);
    if (index == -1) return false;
    if (_findByEmail(all, cipher, email, excludeId: id) != null) return false;
    final String? password = newPassword?.trim();
    final bool changePassword = password != null && password.isNotEmpty;
    final List<_StoredAccount> updated = [...all];
    updated[index] = _StoredAccount(
      id: id,
      encryptedName: cipher.encryptText(name.trim()),
      encryptedEmail: cipher.encryptText(email.trim()),
      encryptedPassword: changePassword
          ? cipher.encryptText(password)
          : all[index].encryptedPassword,
    );
    await _writeAll(prefs, updated);
    return true;
  }

  static List<_StoredAccount> _readAll(SharedPreferences prefs) {
    final String? raw = prefs.getString(_accountsKey);
    if (raw == null || raw.isEmpty) return [];
    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (dynamic item) =>
              _StoredAccount.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  static Future<void> _writeAll(
    SharedPreferences prefs,
    List<_StoredAccount> accounts,
  ) async {
    final String raw = jsonEncode(
      accounts.map((_StoredAccount item) => item.toJson()).toList(),
    );
    await prefs.setString(_accountsKey, raw);
  }

  static Future<void> _markSignedIn(SharedPreferences prefs, String id) async {
    await prefs.setString(_currentIdKey, id);
    await prefs.setBool(_signedInKey, true);
  }

  static _StoredAccount? _findByEmail(
    List<_StoredAccount> accounts,
    _AesCipher cipher,
    String email, {
    String? excludeId,
  }) {
    final String target = email.trim().toLowerCase();
    for (final _StoredAccount stored in accounts) {
      if (stored.id == excludeId) continue;
      final String storedEmail = cipher
          .decryptText(stored.encryptedEmail)
          .trim()
          .toLowerCase();
      if (storedEmail == target) return stored;
    }
    return null;
  }

  static Akun _toAkun(_StoredAccount stored, _AesCipher cipher) {
    return Akun(
      id: stored.id,
      name: cipher.decryptText(stored.encryptedName),
      email: cipher.decryptText(stored.encryptedEmail),
    );
  }

  static String _newId() {
    final Random random = Random.secure();
    return List<String>.generate(
      8,
      (int index) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }
}

class _StoredAccount {
  const _StoredAccount({
    required this.id,
    required this.encryptedName,
    required this.encryptedEmail,
    required this.encryptedPassword,
  });

  factory _StoredAccount.fromJson(Map<String, dynamic> json) {
    return _StoredAccount(
      id: json['id'] as String,
      encryptedName: json['encryptedName'] as String,
      encryptedEmail: json['encryptedEmail'] as String,
      encryptedPassword: json['encryptedPassword'] as String,
    );
  }

  final String id;

  final String encryptedName;

  final String encryptedEmail;

  final String encryptedPassword;

  Map<String, String> toJson() {
    return <String, String>{
      'id': id,
      'encryptedName': encryptedName,
      'encryptedEmail': encryptedEmail,
      'encryptedPassword': encryptedPassword,
    };
  }
}

class _AesCipher {
  const _AesCipher(this._encrypter, this._iv);
  final encrypt.Encrypter _encrypter;
  final encrypt.IV _iv;

  static Future<_AesCipher> load(SharedPreferences prefs) async {
    final String? savedKey = prefs.getString(_aesKeyKey);
    final String? savedIv = prefs.getString(_aesIvKey);
    final encrypt.Key key;
    final encrypt.IV iv;
    if (savedKey != null && savedIv != null) {
      key = encrypt.Key.fromBase64(savedKey);
      iv = encrypt.IV.fromBase64(savedIv);
    } else {
      key = encrypt.Key.fromSecureRandom(32);
      iv = encrypt.IV.fromSecureRandom(16);
      await prefs.setString(_aesKeyKey, key.base64);
      await prefs.setString(_aesIvKey, iv.base64);
    }
    return _AesCipher(encrypt.Encrypter(encrypt.AES(key)), iv);
  }
  String encryptText(String plain) {
    return _encrypter.encrypt(plain, iv: _iv).base64;
  }
  String decryptText(String cipherText) {
    return _encrypter.decrypt64(cipherText, iv: _iv);
  }
}