import 'package:flutter/material.dart';
import 'package:taskflow/core/l10n/app_loc.dart';
import '../../core/theme/colors.dart';

class ColorField extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  final String? label;

  const ColorField({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
  });

  @override
  Widget build(BuildContext ctx) {
    final l = L.of(ctx)!;
    final isDark = Theme.of(ctx).brightness == Brightness.dark;
    
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label ?? l.color,
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: C.projectColors.map((c) {
          final selected = c == value;
          return GestureDetector(
            onTap: () => onChanged(c),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Color(c),
                shape: BoxShape.circle,
                border: selected
                    ? Border.all(
                        color: isDark ? C.textPrimary : Colors.black,
                        width: 3,
                      )
                    : null,
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: Color(c).withOpacity(0.4),
                          blurRadius: 8,
                          spreadRadius: 2,
                        )
                      ]
                    : null,
              ),
              child: selected
                  ? const Icon(Icons.check, size: 18, color: Colors.white)
                  : null,
            ),
          );
        }).toList(),
      ),
    );
  }
}
