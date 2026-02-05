import 'package:flutter/material.dart';

class SectionDivider extends StatelessWidget {
  const SectionDivider({
    super.key,
    required this.text,
    this.thickness = 1,
    this.fontSize = 14,
    this.dividerColor,
    this.textColor,
    this.spacing = 12,
    this.height = 24,
  });

  final String text;
  final double thickness;
  final double fontSize;
  final Color? dividerColor;
  final Color? textColor;
  final double spacing;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: height,
      child: Row(
        children: [
          Expanded(
            child: Divider(
              thickness: thickness,
              color: dividerColor ?? theme.dividerColor,
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing),
            child: Text(
              text,
              style: TextStyle(fontSize: fontSize, color: Color(0xffD1D5DB)),
            ),
          ),
          Expanded(
            child: Divider(
              thickness: thickness,
              color: dividerColor ?? theme.dividerColor,
            ),
          ),
        ],
      ),
    );
  }
}
