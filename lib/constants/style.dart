import 'package:flutter/material.dart';

OutlineInputBorder get border => OutlineInputBorder(
  borderRadius: BorderRadius.circular(16),
  borderSide: const BorderSide(color: Color(0xFFDBDFE9), width: 1.5),
);

OutlineInputBorder get borderEnabled => OutlineInputBorder(
  borderRadius: BorderRadius.circular(16),
  borderSide: const BorderSide(color: Color(0xFFD1D5DB), width: 1.5),
);
