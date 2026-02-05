import 'dart:async';
import 'package:flutter/material.dart';
import 'package:watch_city/constants/colors.dart';

class DangerousAlert {
  static Future<void> show(
    BuildContext context, {
    required String title,
    String? desc,
    String confirmText = 'ลองใหม่อีกครั้ง',
    IconData icon = Icons.error_outline,
    VoidCallback? onConfirm,
    int? autoDismissSeconds,
  }) async {
    Timer? timer;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        if (autoDismissSeconds != null) {
          timer = Timer(Duration(seconds: autoDismissSeconds), () {
            if (Navigator.of(dialogContext).canPop()) {
              Navigator.of(dialogContext).pop();
            }
          });
        }

        final bool showBorderIcon = icon != Icons.error_outline;

        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showBorderIcon)
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: kRedColor, width: 5),
                    ),
                    child: Icon(icon, size: 40, color: kRedColor),
                  )
                else
                  Icon(icon, size: 70, color: kRedColor),

                const SizedBox(height: 16),

                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                if (desc != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    desc,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                ],

                if (autoDismissSeconds == null) ...[
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kRedColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      onPressed: () {
                        timer?.cancel();
                        if (Navigator.of(dialogContext).canPop()) {
                          Navigator.of(dialogContext).pop();
                        }
                        onConfirm?.call();
                      },
                      child: Text(
                        confirmText,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );

    timer?.cancel();
  }
}
