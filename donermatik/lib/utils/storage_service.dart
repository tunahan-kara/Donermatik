import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static Future<void> saveActiveUnits(List<String> ids) async =>
      (await SharedPreferences.getInstance()).setStringList(
        'active_units',
        ids,
      );

  static Future<List<String>?> loadActiveUnits() async =>
      (await SharedPreferences.getInstance()).getStringList('active_units');

  static Future<void> saveUnitPrice(String id, double price) async =>
      (await SharedPreferences.getInstance()).setDouble(
        'unit_price_$id',
        price,
      );

  static Future<double?> loadUnitPrice(String id) async =>
      (await SharedPreferences.getInstance()).getDouble('unit_price_$id');

  static Future<void> saveCustomUnits(List<Map<String, dynamic>> units) async =>
      _saveMaps('custom_units', units);

  static Future<List<Map<String, dynamic>>> loadCustomUnits() async =>
      _loadMaps('custom_units');

  static Future<void> saveSubscriptions(
    List<Map<String, dynamic>> subs,
  ) async => _saveMaps('subscriptions', subs);

  static Future<List<Map<String, dynamic>>> loadSubscriptions() async =>
      _loadMaps('subscriptions');

  static Future<void> _saveMaps(
    String key,
    List<Map<String, dynamic>> maps,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(key, maps.map(jsonEncode).toList());
  }

  static Future<List<Map<String, dynamic>>> _loadMaps(String key) async {
    final values =
        (await SharedPreferences.getInstance()).getStringList(key) ?? const [];
    final result = <Map<String, dynamic>>[];
    for (final value in values) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is Map) result.add(Map<String, dynamic>.from(decoded));
      } catch (_) {
        final legacy = _decodeLegacyMap(value);
        if (legacy.isNotEmpty) result.add(legacy);
      }
    }
    return result;
  }

  static Map<String, dynamic> _decodeLegacyMap(String value) {
    if (!value.startsWith('{') || !value.endsWith('}')) return {};
    final output = <String, dynamic>{};
    for (final pair in value.substring(1, value.length - 1).split(', ')) {
      final divider = pair.indexOf(': ');
      if (divider > 0) {
        output[pair.substring(0, divider)] = pair.substring(divider + 2);
      }
    }
    return output;
  }
}
