// language: dart
import 'package:flutter/material.dart';

import '../../constants/colors.dart';

class BuildLogo extends StatelessWidget {
  const BuildLogo({Key? key, this.title, this.subtitle}) : super(key: key);

  final String? title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: const TextSpan(
            text: 'City',
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: kGreenColor,
            ),
            children: [
              TextSpan(
                text: 'Watch',
                style: TextStyle(color: kOrangeColor),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (title != null)
          Text(
            "${title}",
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text("${subtitle}", style: const TextStyle(fontSize: 16)),
        ],
      ],
    );
  }
}
