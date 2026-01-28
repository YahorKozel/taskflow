import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:taskflow/core/l10n/app_loc.dart';

class DateField extends StatelessWidget {
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final String? label;
  final DateTime? firstDate;
  final DateTime? lastDate;

  const DateField({
    super.key,
    this.value,
    required this.onChanged,
    this.label,
    this.firstDate,
    this.lastDate,
  });

  Future<void> _pick(BuildContext ctx) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: ctx,
      initialDate: value ?? now,
      firstDate: firstDate ?? now.subtract(const Duration(days: 365)),
      lastDate: lastDate ?? now.add(const Duration(days: 365 * 5)),
    );
    if (date != null) {
      onChanged(date);
    }
  }

  @override
  Widget build(BuildContext ctx) {
    final l = L.of(ctx)!;
    final fmt = DateFormat.yMMMd(Localizations.localeOf(ctx).languageCode);
    
    return InkWell(
      onTap: () => _pick(ctx),
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label ?? l.dueDate,
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (value != null)
                IconButton(
                  icon: const Icon(Icons.clear, size: 20),
                  onPressed: () => onChanged(null),
                ),
              const Icon(Icons.calendar_today),
              const SizedBox(width: 12),
            ],
          ),
        ),
        child: Text(
          value != null ? fmt.format(value!) : l.pickDate,
          style: value == null
              ? TextStyle(color: Theme.of(ctx).hintColor)
              : null,
        ),
      ),
    );
  }
}
