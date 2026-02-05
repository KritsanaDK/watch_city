import 'package:flutter/material.dart';

class CategorySwitchRow extends StatelessWidget {
  final String assetPath;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color activeTrackColor;

  const CategorySwitchRow({
    super.key,
    required this.assetPath,
    required this.label,
    required this.value,
    required this.onChanged,
    this.activeTrackColor = const Color(0xff3E97FF),
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset(assetPath),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: Colors.white,
          activeTrackColor: activeTrackColor,
          inactiveThumbColor: Colors.white,
          inactiveTrackColor: Colors.grey.shade300,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          splashRadius: 0,
          overlayColor: MaterialStateProperty.all(Colors.transparent),
          thumbColor: MaterialStateProperty.resolveWith<Color>(
            (_) => Colors.white,
          ),
          trackOutlineColor: MaterialStateProperty.all(Colors.transparent),
        ),
      ],
    );
  }
}
