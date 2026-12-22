import 'package:shared_preferences/shared_preferences.dart';

import 'package:if31_pab1_projectuas_sumselgo/models/akun.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/akun_service.dart';

class FavoriteService {
  const FavoriteService._();

  static String _keyFor(String accountId) => 'favorites_$accountId';

  static Future<List<String>> getFavoriteIds() async {
    final Akun? akun = await AkunService.getCurrentAccount();
    if (akun == null) return <String>[];
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return List<String>.of(
      prefs.getStringList(_keyFor(akun.id)) ?? <String>[],
    );
  }

  static Future<bool> isFavorite(String destinasiId) async {
    final List<String> ids = await getFavoriteIds();
    return ids.contains(destinasiId);
  }

  static Future<bool?> toggle(String destinasiId) async {
    final Akun? akun = await AkunService.getCurrentAccount();
    if (akun == null) return null;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String key = _keyFor(akun.id);
    final List<String> ids = List<String>.of(
      prefs.getStringList(key) ?? <String>[],
    );
    final bool isNowFavorite = !ids.remove(destinasiId);
    if (isNowFavorite) ids.add(destinasiId);
    await prefs.setStringList(key, ids);
    return isNowFavorite;
  }
}