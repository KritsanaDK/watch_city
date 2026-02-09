import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/notification_log.dart';

class NotificationLogService {
  static const _key = 'notification_logs';

  static Future<void> save(NotificationLog log) async {
    final prefs = await SharedPreferences.getInstance();

    final raw = prefs.getStringList(_key) ?? [];
    raw.insert(0, jsonEncode(log.toJson())); // insert หน้า → ล่าสุดอยู่บน

    // จำกัด log สูงสุด 100 รายการ
    if (raw.length > 100) raw.removeLast();

    await prefs.setStringList(_key, raw);
  }

  static Future<List<NotificationLog>> load() async {
    final prefs = await SharedPreferences.getInstance();

    final raw = prefs.getStringList(_key) ?? [];

    return raw.map((e) => NotificationLog.fromJson(jsonDecode(e))).toList();
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
