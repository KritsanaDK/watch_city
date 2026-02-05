// dart
import 'package:flutter/material.dart';

import '../model/history_mode.dart';

class ReportListItem extends StatelessWidget {
  final HistoryMode? mode;

  const ReportListItem({super.key, this.mode});

  @override
  Widget build(BuildContext context) {
    final resolvedMode = mode ?? HistoryMode.reported;
    final leadingAsset = resolvedMode.leadingAsset;
    final title = resolvedMode.title;

    return Container(
      margin: EdgeInsets.only(left: 10),
      width: 150,
      height: 30,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(width: 8),
          Image.asset(leadingAsset, width: 20, height: 20),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 12,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
