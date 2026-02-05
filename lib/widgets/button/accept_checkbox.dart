import 'package:flutter/material.dart';

import '../../constants/colors.dart';

class AcceptCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool?> onChanged;

  const AcceptCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Checkbox(
          value: value,
          activeColor: Color(0xff3E97FF),
          onChanged: onChanged,
          side: const BorderSide(color: Colors.grey, width: 1.5),
        ),
        Expanded(
          child: GestureDetector(
            onTap: () => onChanged(!value),
            child: RichText(
              text: const TextSpan(
                text: 'ยอมรับ ',
                style: TextStyle(fontSize: 13, color: kBlackColor),
                children: [
                  TextSpan(
                    text: 'เงื่อนไขการใช้บริการ',
                    style: TextStyle(color: kGreenColor),
                  ),
                  TextSpan(
                    text: ' และนโยบายความเป็นส่วนตัว',
                    style: TextStyle(color: kBlackColor),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
