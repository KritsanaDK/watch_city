import 'package:flutter/material.dart';

class LabelWithAsterisk extends StatelessWidget {
  final String text;
  final bool showAsterisk;
  final TextAlign textAlign;
  final double fontSize;
  final FontWeight fontWeight;

  const LabelWithAsterisk({
    super.key,
    required this.text,
    this.showAsterisk = false,
    this.textAlign = TextAlign.left,
    this.fontSize = 16,
    this.fontWeight = FontWeight.w500,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: RichText(
        textAlign: textAlign,
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: fontSize,
            color: Colors.black,
            fontWeight: fontWeight,
            letterSpacing: 0.5,
          ),
          children: showAsterisk
              ? const [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: Colors.red),
                  ),
                ]
              : const [],
        ),
      ),
    );
  }
}
