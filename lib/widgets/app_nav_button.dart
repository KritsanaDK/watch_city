import 'package:flutter/material.dart';

class AppNavButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String label;
  final Color color;
  final IconData icon;
  final bool iconOnRight;

  const AppNavButton({
    Key? key,
    this.onPressed,
    required this.label,
    required this.icon,
    this.iconOnRight = false,
    this.color = const Color(0xff9CA3AF),
  }) : super(key: key);

  factory AppNavButton.previous({
    VoidCallback? onPressed,
    String label = 'ก่อนหน้า',
    Color color = const Color(0xff9CA3AF),
  }) {
    return AppNavButton(
      onPressed: onPressed,
      label: label,
      icon: Icons.arrow_back_ios,
      iconOnRight: false,
      color: color,
    );
  }

  factory AppNavButton.next({
    VoidCallback? onPressed,
    String label = 'ถัดไป',
    Color color = const Color(0xff9CA3AF),
  }) {
    return AppNavButton(
      onPressed: onPressed,
      label: label,
      icon: Icons.arrow_forward_ios,
      iconOnRight: true,
      color: color,
    );
  }

  @override
  Widget build(BuildContext context) {
    final handler = onPressed ?? () => Navigator.pop(context);
    final children = <Widget>[
      Icon(icon, size: 16, color: color),
      const SizedBox(width: 6),
      Text(label, style: TextStyle(color: color)),
    ];
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: color),
        ),
      ),
      onPressed: handler,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: iconOnRight ? children.reversed.toList() : children,
      ),
    );
  }
}
