import 'package:flutter/material.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.keyboardType,
    required this.prefixIcon,
    this.obscureText = false,
    this.suffixIcon,
    this.textInputAction,
    this.onFieldSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType keyboardType;
  final IconData prefixIcon;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      textInputAction: textInputAction,
      autofillHints: label == 'Email'
          ? const <String>[AutofillHints.username, AutofillHints.email]
          : const <String>[AutofillHints.password],
      onFieldSubmitted: onFieldSubmitted,
      validator: (String? value) {
        final String input = value?.trim() ?? '';
        if (input.isEmpty) {
          return '$label is required.';
        }
        if (label == 'Email' &&
            !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(input)) {
          return 'Enter a valid email address.';
        }
        if (label == 'Password' && value!.length < 6) {
          return 'Password must contain at least 6 characters.';
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(prefixIcon),
        suffixIcon: suffixIcon,
      ),
    );
  }
}
