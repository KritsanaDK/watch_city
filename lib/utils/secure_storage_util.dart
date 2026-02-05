import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageUtil {
  SecureStorageUtil._(); // ❌ ป้องกันการ new

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  // =====================
  // STRING
  // =====================
  static Future<void> writeString(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  static Future<String?> readString(String key) async {
    return await _storage.read(key: key);
  }

  // =====================
  // OBJECT (JSON)
  // =====================
  static Future<void> writeObject(
    String key,
    Map<String, dynamic> value,
  ) async {
    await _storage.write(key: key, value: jsonEncode(value));
  }

  static Future<Map<String, dynamic>?> readObject(String key) async {
    final data = await _storage.read(key: key);
    if (data == null) return null;
    return jsonDecode(data) as Map<String, dynamic>;
  }

  // =====================
  // DELETE
  // =====================
  static Future<void> delete(String key) async {
    await _storage.delete(key: key);
  }

  static Future<void> clear() async {
    await _storage.deleteAll();
  }

  // =====================
  // CHECK
  // =====================
  static Future<bool> hasKey(String key) async {
    return await _storage.containsKey(key: key);
  }
}
