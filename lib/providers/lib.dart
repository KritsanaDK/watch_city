import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

String formatThaiDate(String isoString) {
  final dateUtc = DateTime.parse(isoString); // UTC
  final dateThai = dateUtc.toLocal(); // แปลงเป็นเวลาเครื่อง (ไทย +7)

  final buddhistYear = dateThai.year + 543;

  return '${dateThai.day.toString().padLeft(2, '0')}/'
      '${dateThai.month.toString().padLeft(2, '0')}/'
      '$buddhistYear '
      '${dateThai.hour.toString().padLeft(2, '0')}:'
      '${dateThai.minute.toString().padLeft(2, '0')}';
}
