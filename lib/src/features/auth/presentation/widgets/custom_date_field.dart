import 'package:flutter/material.dart';
import 'package:kidia/src/features/auth/presentation/widgets/custom_text_field.dart';

class CustomDateField extends StatelessWidget {
  final String labelText;
  final String hintText;
  final TextEditingController controller;
  final VoidCallback onTap;

  const CustomDateField({
    super.key,
    required this.labelText,
    required this.hintText,
    required this.controller,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      labelText: labelText,
      hintText: hintText,
      controller: controller,
      readOnly: true,
      onTap: onTap,
      obscureText: false,
    );
  }
}
