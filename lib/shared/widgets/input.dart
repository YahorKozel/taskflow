import 'package:flutter/material.dart';

class Input extends StatelessWidget {
  final TextEditingController? ctrl;
  final String? label;
  final String? hint;
  final String? error;
  final int maxLines;
  final bool obscure;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;

  const Input({
    super.key,
    this.ctrl,
    this.label,
    this.hint,
    this.error,
    this.maxLines = 1,
    this.obscure = false,
    this.keyboardType,
    this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext ctx) {
    return TextFormField(
      controller: ctrl,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: error,
      ),
      maxLines: maxLines,
      obscureText: obscure,
      keyboardType: keyboardType,
      onChanged: onChanged,
      validator: validator,
    );
  }
}

class InputArea extends StatelessWidget {
  final TextEditingController? ctrl;
  final String? label;
  final String? hint;
  final int minLines;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  const InputArea({
    super.key,
    this.ctrl,
    this.label,
    this.hint,
    this.minLines = 3,
    this.maxLines = 5,
    this.onChanged,
  });

  @override
  Widget build(BuildContext ctx) {
    return TextFormField(
      controller: ctrl,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        alignLabelWithHint: true,
      ),
      minLines: minLines,
      maxLines: maxLines,
      onChanged: onChanged,
    );
  }
}
