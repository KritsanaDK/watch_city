import 'package:flutter/material.dart';

import '../../constants/style.dart';
import '../text/label_with_asterisk.dart';

class SecurityQuestionItem extends StatelessWidget {
  const SecurityQuestionItem({
    super.key,
    required this.index,
    required this.questions,
    required this.selectedIds,
    required this.questionId,
    required this.onQuestionChanged,
    required this.answerController,
    this.onAnswerChanged,
  });

  final int index;
  final List questions;
  final List<String> selectedIds;
  final String? questionId;
  final ValueChanged<String?> onQuestionChanged;
  final TextEditingController answerController;
  final ValueChanged<String>? onAnswerChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabelWithAsterisk(
          text: index == -1 ? 'คำถาม' : 'คำถามข้อที่ ${index + 1}',
          showAsterisk: true,
        ),
        const SizedBox(height: 10),

        DropdownButtonFormField<String>(
          initialValue: questionId,
          isExpanded: true,

          items: questions
              .where((q) {
                final id = q['id'] as String;
                return !selectedIds.contains(id) || questionId == id;
              })
              .map<DropdownMenuItem<String>>(
                (q) => DropdownMenuItem<String>(
                  value: q['id'],
                  child: Text(q['question'], overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: onQuestionChanged,
          validator: (v) => v == null ? 'กรุณาเลือกคำถาม' : null,
          decoration: _decoration(hintText: 'กรุณาเลือกคำถาม'),
        ),

        const SizedBox(height: 16),

        LabelWithAsterisk(
          text: index == -1 ? 'คำตอบ' : 'คำตอบ ${index + 1}',
          showAsterisk: true,
        ),
        const SizedBox(height: 10),

        TextFormField(
          controller: answerController,
          maxLength: 20,
          onChanged: onAnswerChanged,
          validator: (v) =>
              v == null || v.trim().isEmpty ? 'กรุณากรอกคำตอบ' : null,
          decoration: _decoration(
            hintText: 'กรุณาระบุคำตอบของท่าน',
            counterText: '',
          ),
        ),

        if (index != -1) ...[
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 30),
        ],
      ],
    );
  }

  InputDecoration _decoration({String? hintText, counterText}) {
    return InputDecoration(
      hintText: hintText,
      filled: true,
      fillColor: Colors.white,
      counterText: counterText,
      errorStyle: const TextStyle(height: 0),
      border: border,
      enabledBorder: border,
      focusedBorder: border,
      errorBorder: border,
      focusedErrorBorder: border,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }
}
