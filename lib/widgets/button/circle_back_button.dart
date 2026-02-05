import 'package:flutter/material.dart';

class CircleBackButton extends StatelessWidget {
  const CircleBackButton({
    super.key,
    this.onTap,
    this.elevation = 4,
    this.size = 44,
    this.iconSize = 18,
    this.backgroundColor = Colors.white,
    this.iconColor = Colors.black,
    this.shadowColor = Colors.black38,
  });

  final VoidCallback? onTap;
  final double elevation;
  final double size;
  final double iconSize;
  final Color backgroundColor;
  final Color iconColor;
  final Color shadowColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Material(
        color: backgroundColor,
        shape: const CircleBorder(),
        elevation: elevation,
        shadowColor: shadowColor,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap ?? () => Navigator.of(context).maybePop(),
          child: SizedBox(
            width: size,
            height: size,
            child: Padding(
              padding: const EdgeInsets.only(left: 5),
              child: Center(
                child: Icon(
                  Icons.arrow_back_ios,
                  size: iconSize,
                  color: iconColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
