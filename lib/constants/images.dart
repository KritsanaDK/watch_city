import 'dart:ui' as ui;

import 'package:flutter/services.dart';

Future<String> getIconAsset(String name) async {
  final path = 'assets/png/$name.png';
  const fallback = '';

  return await assetExists(path) ? path : fallback;
}

Future<bool> assetExists(String assetPath) async {
  try {
    await rootBundle.load(assetPath);
    return true;
  } catch (_) {
    return false;
  }
}
