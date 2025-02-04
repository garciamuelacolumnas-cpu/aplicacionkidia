import 'package:flutter/material.dart';
import 'package:kidia/src/features/auth/presentation/widgets/custom_text_field.dart';

class CustomDropdownField extends StatelessWidget {
  final String labelText;
  final String hintText;
  final TextEditingController controller;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const CustomDropdownField({
    super.key,
    required this.labelText,
    required this.hintText,
    required this.controller,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      labelText: labelText,
      hintText: hintText,
      controller: controller,
      obscureText: false,
      readOnly: true,
      onTap: () async {
        final String? selectedOption = await showDialog<String>(
          context: context,
          builder: (BuildContext context) {
            return SimpleDialog(
              title: Text(hintText),
              children: items
                  .map(
                    (item) => SimpleDialogOption(
                      onPressed: () {
                        Navigator.pop(context, item);
                      },
                      child: Text(item),
                    ),
                  )
                  .toList(),
            );
          },
        );

        if (selectedOption != null) {
          onChanged(selectedOption);
        }
      },
    );
  }
}
