import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class SharedPref {
  static void remove(String key) async => (await SharedPreferences.getInstance()).remove(key);

  static Future<void> savePreferenceValue(String key, Object value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is String) {
      prefs.setString(key, value);
    } else if (value is int) {
      prefs.setInt(key, value);
    } else if (value is double) {
      prefs.setDouble(key, value);
    } else if (value is bool) {
      prefs.setBool(key, value);
    } else if (value is List<String>) {
      prefs.setStringList(key, value);
    } else {
      prefs.setString(key, json.encode(value));
    }
  }

  static Future<dynamic> readPreference(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final result = prefs.get(key);
    switch (result.runtimeType) {
      case String:
        return result as String;
      case int:
        return result as int;
      case bool:
        return result as bool;
      case List:
        return result as List;
      default:
        return null;
    }
  }

  static Future<dynamic> readPreferenceValue(String key, PrefEnum value) async {
    final prefs = await SharedPreferences.getInstance();
    switch (value) {
      case PrefEnum.string:
        return prefs.getString(key) ?? "";
      case PrefEnum.int:
        return prefs.getInt(key) ?? 0;
      case PrefEnum.double:
        return prefs.getDouble(key) ?? 0;
      case PrefEnum.bool:
        return prefs.getBool(key) ?? false;
      case PrefEnum.list:
        return (prefs.getStringList(key) ?? <String>[]);
      case PrefEnum.model:
        return json.decode(prefs.getString(key)!);
      }
  }

  // static Future<bool> isLoggedIn() async {
  //   bool isLoggedIn = await readPreferenceValue(isLogin, PrefEnum.BOOL);
  //   return isLoggedIn;
  // }

  static Future<void> clearAllSharedPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.clear();
  }

  static Future<void> removePrefData(String key) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.remove(key);
  }

}

enum PrefEnum { string, int, double, bool, list, model }
