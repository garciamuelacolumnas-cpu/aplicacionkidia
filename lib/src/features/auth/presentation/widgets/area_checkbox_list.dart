import 'package:flutter/material.dart';
import '../../../../core/constants/palette.dart';

class AreaCheckboxList extends StatelessWidget {
  final List<String> areas;
  final Map<String, bool> selectedAreas;
  final Function(String area, bool value) onChanged;

  const AreaCheckboxList({
    super.key,
    required this.areas,
    required this.selectedAreas,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Dividimos la lista de áreas en dos listas para las dos columnas
    List<List<String>> columns = [[], []];
    for (int i = 0; i < areas.length; i++) {
      columns[i % 2].add(areas[i]);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: columns[0].map((area) {
              return _buildCheckboxTile(context, area);
            }).toList(),
          ),
        ),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: columns[1].map((area) {
              return _buildCheckboxTile(context, area);
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildCheckboxTile(BuildContext context, String area) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          vertical: 2.0), // Reduce el espacio vertical entre checkboxes
      child: Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: Checkbox(
              value: selectedAreas[area],
              onChanged: (value) {
                onChanged(area, value ?? false);
              },
              activeColor: Palette.primaryColor,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              area,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontSize: 14),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
