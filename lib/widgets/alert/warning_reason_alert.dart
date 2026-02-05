import 'package:flutter/material.dart';

import '../../constants/colors.dart';
import '../button/rounded_elevated_button.dart';
import '../text/label_with_asterisk.dart';
import 'dangerous_alert.dart';

class WarningReasonAlert {
  static Future<void> show(
    BuildContext context, {
    required String title,
    String? desc,
    String confirmText = 'ตกลง',
    String cancelText = 'ยกเลิก',
    required ValueChanged<String> onConfirm,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return _WarningReasonDialog(
          title: title,
          desc: desc,
          confirmText: confirmText,
          cancelText: cancelText,
          onConfirm: onConfirm,
        );
      },
    );
  }
}

/// ===============================
/// Dialog Widget
/// ===============================
class _WarningReasonDialog extends StatefulWidget {
  const _WarningReasonDialog({
    required this.title,
    required this.confirmText,
    required this.cancelText,
    required this.onConfirm,
    this.desc,
  });

  final String title;
  final String? desc;
  final String confirmText;
  final String cancelText;
  final ValueChanged<String> onConfirm;

  @override
  State<_WarningReasonDialog> createState() => _WarningReasonDialogState();
}

class _WarningReasonDialogState extends State<_WarningReasonDialog> {
  final TextEditingController _reasonController = TextEditingController();
  bool _isValid = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  void _onConfirm() {
    final reason = _reasonController.text.trim();
    if (reason.isEmpty) {
      return;
    }

    Navigator.of(context).pop();
    widget.onConfirm(reason);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: MediaQuery.of(context).viewInsets, // กัน keyboard ดัน
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                size: 60,
                color: Colors.orange,
              ),
              const SizedBox(height: 16),

              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),

              if (widget.desc != null) ...[
                const SizedBox(height: 8),
                Text(
                  widget.desc!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15),
                ),
              ],

              const SizedBox(height: 16),

              const LabelWithAsterisk(
                text: 'กรุณาระบุเหตุผลที่ยกเลิก',
                showAsterisk: true,
              ),

              const SizedBox(height: 8),

              TextField(
                controller: _reasonController,
                autofocus: true,
                maxLength: 200,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  hintText: 'กรุณาระบุเหตุผลที่ยกเลิก',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setState(() {
                    _isValid = value.trim().isNotEmpty;
                  });
                },
                onSubmitted: (_) => _onConfirm(),
              ),

              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: RoundedElevatedButton(
                      borderRadius: 6,

                      backgroundColor: _reasonController.text.isEmpty
                          ? Colors.white38
                          : const Color(0xffEBBC23),
                      textColor: _reasonController.text.isEmpty
                          ? Colors.black
                          : kWhiteColor,
                      label: widget.confirmText,
                      onPressed: _isValid ? _onConfirm : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: RoundedElevatedButton(
                      borderRadius: 6,
                      backgroundColor: const Color(0xffF9F9F9),
                      textColor: kBlackColor,
                      label: widget.cancelText,
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
