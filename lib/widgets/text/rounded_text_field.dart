import 'package:flutter/material.dart';

import '../../constants/colors.dart';
import '../../constants/style.dart';

class RoundedTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData? prefixIcon;
  final TextInputType keyboardType;
  final bool obscureText;
  final bool showClear;
  final String? Function(String?)? validator;
  final AutovalidateMode autovalidateMode;

  const RoundedTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.prefixIcon,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.showClear = false,
    this.validator,
    this.autovalidateMode = AutovalidateMode.disabled,
  });

  @override
  State<RoundedTextField> createState() => _RoundedTextFieldState();
}

class _RoundedTextFieldState extends State<RoundedTextField> {
  late bool _obscure;

  @override
  void initState() {
    super.initState();
    _obscure = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      obscureText: _obscure,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintStyle: TextStyle(color: kGrayColor),
        prefixIcon: widget.prefixIcon != null
            ? Icon(widget.prefixIcon, color: kGreenColor)
            : null,
        suffixIcon: widget.obscureText
            ? IconButton(
                icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                color: kGrayColor,
                onPressed: () => setState(() => _obscure = !_obscure),
              )
            : (widget.showClear
                  ? (widget.controller.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              widget.controller.clear();
                              setState(() {}); // update clear button visibility
                            },
                          )
                        : null)
                  : null),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14.0,
          horizontal: 12.0,
        ),
        filled: true,
        fillColor: Colors.white,
        border: border,
        errorBorder: border,
        enabledBorder: border,
        focusedBorder: border,
        focusedErrorBorder: border,
      ),
      onChanged: (_) {
        if (widget.showClear) setState(() {}); // refresh clear button
      },
    );
  }
}
