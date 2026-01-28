import 'package:flutter/material.dart';
import 'package:taskflow/core/l10n/app_loc.dart';
import '../../core/theme/colors.dart';
import '../../data/models/task.dart';

class PriorityField extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  final String? label;

  const PriorityField({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
  });

  @override
  Widget build(BuildContext ctx) {
    final l = L.of(ctx)!;
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label ?? l.priority,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: value,
          isExpanded: true,
          isDense: true,
          items: Priority.values.map((p) {
            return DropdownMenuItem(
              value: p.val,
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: C.priorityColor(p.val),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(_label(l, p.val)),
                ],
              ),
            );
          }).toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }

  String _label(L l, int v) {
    switch (v) {
      case 3:
        return l.critical;
      case 2:
        return l.high;
      case 1:
        return l.medium;
      default:
        return l.low;
    }
  }
}

class PriorityBadge extends StatelessWidget {
  final int value;

  const PriorityBadge({super.key, required this.value});

  @override
  Widget build(BuildContext ctx) {
    final c = C.priorityColor(value);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.withOpacity(0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        _text,
        style: TextStyle(
          color: c,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  String get _text {
    switch (value) {
      case 3:
        return '!!!';
      case 2:
        return '!!';
      case 1:
        return '!';
      default:
        return '·';
    }
  }
}

class TypeBadge extends StatelessWidget {
  final String text;
  final Color color;

  const TypeBadge({
    super.key,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext ctx) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
