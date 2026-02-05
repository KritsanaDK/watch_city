import 'package:flutter/material.dart';

import '../constants/colors.dart';

class BuildDivider extends StatelessWidget {
  const BuildDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return SizedBox(
      width: size.width * 0.75,
      child: const Center(
        child: Divider(height: 0, color: kGrayColor, thickness: 1),
      ),
    );
  }
}
