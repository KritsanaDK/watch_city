// dart
import 'package:flutter/material.dart';

import '../constants/colors.dart';

class CheckboxMessage extends StatefulWidget {
  final String message;
  final Color color;
  final bool initialValue;
  final ValueChanged<bool>? onChanged;

  const CheckboxMessage({
    Key? key,
    required this.message,
    required this.color,
    this.initialValue = false,
    this.onChanged,
  }) : super(key: key);

  @override
  State<CheckboxMessage> createState() => _CheckboxMessageState();
}

class _CheckboxMessageState extends State<CheckboxMessage> {
  late bool _checked;

  @override
  void initState() {
    super.initState();
    _checked = widget.initialValue;
  }

  void _onChanged(bool? value) {
    final newValue = value ?? false;
    setState(() => _checked = newValue);
    widget.onChanged?.call(newValue);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            widget.message,
            style: const TextStyle(
              fontSize: 16,
              color: kBlackColor,
              letterSpacing: 0.25,
            ),
          ),
          Checkbox(
            value: _checked,
            onChanged: _onChanged,
            checkColor: Colors.white,
            fillColor: WidgetStateProperty.resolveWith<Color?>((
              Set<WidgetState> states,
            ) {
              if (states.contains(WidgetState.selected)) {
                return widget.color; // background when checked
              }
              return widget.color; // background when unchecked
            }),
            side: BorderSide.none, // <-- must be BorderSide? now
          ),
        ],
      ),
    );
  }
}
