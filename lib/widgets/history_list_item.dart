import 'package:flutter/material.dart';

import '../model/history_mode.dart';

class HistoryListItem extends StatelessWidget {
  final String reporter;
  final String dateTime;
  final HistoryMode? mode;
  final double imageWidth;
  final VoidCallback? onTap;

  const HistoryListItem({
    super.key,
    required this.reporter,
    required this.dateTime,
    this.mode,
    this.imageWidth = 40, // ลดจาก 50 กัน overflow
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedMode = mode ?? HistoryMode.reported;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Leading icon
                  Image.asset(
                    resolvedMode.leadingAsset,
                    width: imageWidth,
                    height: imageWidth,
                    fit: BoxFit.contain,
                  ),

                  const SizedBox(width: 12),

                  /// Text content (ยอมถูกบีบ ไม่ overflow)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          resolvedMode.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (reporter.isNotEmpty) ...[
                          Text(
                            "ผู้แจ้ง: $reporter",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 4),
                        ],
                        Text(
                          "วันที่ เวลาที่แจ้ง: $dateTime น.",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  /// Trailing icon (จำกัดขนาดชัดเจน)
                  SizedBox(
                    width: 32,
                    height: 32,
                    child: Image.asset(
                      resolvedMode.trailingAsset,
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}
