import 'package:flutter/material.dart';
import 'package:kidia/src/features/auth/presentation/widgets/custom_text_field.dart';

class AreaDetailField extends StatelessWidget {
  final String areaName;
  final TextEditingController controller;

  const AreaDetailField({
    super.key,
    required this.areaName,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      labelText: areaName,
      hintText: 'Escribe aquí',
      controller: controller,
      maxLines: 2,
      obscureText: false,
    );
  }
}
