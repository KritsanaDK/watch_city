import 'package:watch_city/widgets/text/label_with_asterisk.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../constants/style.dart';

class TextInput extends StatefulWidget {
  const TextInput({
    super.key,
    required this.controller,
    required this.inputTextTitle,
    required this.inputHint,
    this.focusedColor,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.showAsterisk = true,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    this.enabled = true,
    this.maxLength,
    this.showCounter = false,
    this.showClear = false,
    this.readOnly = false,
  });

  final TextEditingController controller;

  final String inputTextTitle;
  final String inputHint;

  final Color? focusedColor;
  final bool obscureText;
  final TextInputType keyboardType;
  final bool showAsterisk;

  final String? Function(String?)? validator;
  final void Function(String?)? onSaved;
  final AutovalidateMode? autovalidateMode;
  final bool enabled;

  final int? maxLength;
  final bool showCounter;
  final bool showClear;
  final bool readOnly;

  @override
  State<TextInput> createState() => _TextInputState();
}

class _TextInputState extends State<TextInput> {
  late bool _obscure;

  @override
  void initState() {
    super.initState();
    _obscure = widget.obscureText;
  }

  List<TextInputFormatter>? get _formatters => widget.maxLength != null
      ? [LengthLimitingTextInputFormatter(widget.maxLength)]
      : null;

  Widget? _buildSuffixIcon() {
    // Password visibility toggle
    if (widget.obscureText) {
      return IconButton(
        icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
        onPressed: () {
          setState(() => _obscure = !_obscure);
        },
      );
    }

    // Clear text button
    if (widget.showClear && widget.controller.text.isNotEmpty) {
      return IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          widget.controller.clear();
          setState(() {});
        },
      );
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Label
        LabelWithAsterisk(
          text: widget.inputTextTitle,
          showAsterisk: widget.showAsterisk,
        ),
        const SizedBox(height: 8),

        /// Input
        TextFormField(
          controller: widget.controller,
          keyboardType: widget.keyboardType,
          obscureText: _obscure,
          validator: widget.validator,
          onSaved: widget.onSaved,
          autovalidateMode: widget.autovalidateMode,
          enabled: widget.enabled,
          maxLength: widget.maxLength,
          inputFormatters: _formatters,
          readOnly: widget.readOnly,

          /// Hide counter text if not needed
          buildCounter: widget.showCounter
              ? null
              : (_, {int? currentLength, int? maxLength, bool? isFocused}) =>
                    const SizedBox.shrink(),

          decoration: InputDecoration(
            isDense: true,
            hintText: widget.inputHint.isNotEmpty
                ? widget.inputHint
                : 'กรุณากรอกข้อมูล',
            hintStyle: const TextStyle(color: Colors.grey, letterSpacing: 0.5),
            filled: true,
            fillColor: widget.readOnly ? const Color(0xFFD1D5DB) : Colors.white,

            border: border,
            enabledBorder: border,
            focusedBorder: border,
            errorBorder: border,
            focusedErrorBorder: border,
            suffixIcon: _buildSuffixIcon(),

            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }
}
