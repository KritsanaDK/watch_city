// dart
import 'package:flutter/material.dart';

import '../../constants/colors.dart';

class RoundedElevatedButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final bool fullWidth;
  final bool isLoading;
  final BorderSide side;

  const RoundedElevatedButton({
    super.key,
    required this.label,
    this.onPressed,
    this.backgroundColor = kGreenColor,
    this.textColor = kWhiteColor,
    this.borderRadius = 16.0,
    this.padding = const EdgeInsets.symmetric(vertical: 14.0),
    this.fullWidth = true,
    this.isLoading = false,
    this.side = BorderSide.none,
  });

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null && !isLoading;

    final Widget child = isLoading
        ? SizedBox(
            height: 16,
            width: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(textColor),
            ),
          )
        : Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          );

    final ButtonStyle style = ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith<Color?>(
        (Set<WidgetState> states) => backgroundColor,
      ),
      shadowColor: WidgetStateProperty.all(Colors.transparent),
      elevation: WidgetStateProperty.all(0),
      padding: WidgetStateProperty.all(padding),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          side: side,
        ),
      ),
    );

    final Widget button = ElevatedButton(
      onPressed: enabled ? onPressed : null,
      style: style,
      child: child,
    );

    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}
