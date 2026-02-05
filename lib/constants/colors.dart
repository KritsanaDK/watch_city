import 'package:flutter/material.dart';

const Color kGreenColor = Color(0xff076A28);
const Color kOrangeColor = Color(0xffFF9000);
const Color kRedColor = Color(0xffE12819);
const Color kYellowColor = Color(0xFFEBBC23);
const Color kPurpleAccentColor = Color(0xFF8E23EB);
const Color kBrightCyanColor = Color(0xFF23DEEB);
const Color kBlackColor = Color(0xFF111827);
const Color kWhiteColor = Color(0xFFFFFFFF);
const Color kGrayColor = Color(0xFF9CA3AF);
const Color kGrayLightColor = Color(0xFFF6F6F6);
const Color kBlue = Color(0xFF3E97FF);

Color hexToColor(String hex) {
  hex = hex.replaceAll('#', '');

  if (hex.length == 6) {
    hex = 'FF$hex'; // ใส่ alpha เต็ม
  }

  return Color(int.parse(hex, radix: 16));
}
