import 'package:flutter/material.dart';

class CustomElevatedMenuButton extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData leadingIcon;
  final String title;
  final Color backgroundColor;
  final Color iconColor;
  final Color arrowColor;

  const CustomElevatedMenuButton({
    super.key,
    required this.onPressed,
    required this.leadingIcon,
    required this.title,
    this.backgroundColor = const Color(0xffF3F4F6),
    this.iconColor = const Color(0xff076A28),
    this.arrowColor = const Color(0xff374151),
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const SizedBox(width: 20),
              Icon(leadingIcon, color: iconColor),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Icon(
              Icons.arrow_forward_ios_outlined,
              color: arrowColor,
              size: 16,
            ),
          ),
        ],
      ),
    );
  }
}
