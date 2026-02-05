import 'package:flutter/material.dart';

class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.text,
    this.barColor = const Color(0xffFF9000),
    this.textColor = Colors.black,
    this.barWidth = 4,
    this.barHeight = 38,
    this.spacing = 8,
    this.fontSize = 16,
    this.fontWeight = FontWeight.w600,
    this.letterSpacing = 0.5,
  });

  final String text;
  final Color barColor;
  final Color textColor;
  final double barWidth;
  final double barHeight;
  final double spacing;
  final double fontSize;
  final FontWeight fontWeight;
  final double letterSpacing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: barWidth,
          height: barHeight,
          decoration: BoxDecoration(
            color: barColor,
            borderRadius: BorderRadius.circular(0),
          ),
        ),
        SizedBox(width: spacing),
        Text(
          text,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: fontWeight,
            letterSpacing: letterSpacing,
            color: textColor,
          ),
        ),
      ],
    );
  }
}
