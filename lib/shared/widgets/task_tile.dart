import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/colors.dart';
import '../../data/models/task.dart';
import 'priority_field.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;
  final VoidCallback? onToggle;
  final VoidCallback? onDel;

  const TaskTile({
    super.key,
    required this.task,
    this.onTap,
    this.onToggle,
    this.onDel,
  });

  @override
  Widget build(BuildContext ctx) {
    final theme = Theme.of(ctx);
    final isDark = theme.brightness == Brightness.dark;
    final locale = Localizations.localeOf(ctx).languageCode;
    final fmt = DateFormat.yMMMd(locale);
    final c = C.priorityColor(task.priority);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? C.bgCard : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isDark ? C.border : Colors.grey.shade300),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(width: 4, height: 40, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: 12),
                Expanded(child: _InfoCol(task: task, fmt: fmt)),
                _Actions(task: task, onToggle: onToggle),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoCol extends StatelessWidget {
  final Task task;
  final DateFormat fmt;

  const _InfoCol({required this.task, required this.fmt});

  @override
  Widget build(BuildContext ctx) {
    final isDark = Theme.of(ctx).brightness == Brightness.dark;
    final isOverdue = _isOverdue;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          task.title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: task.isDone ? C.textSecondary : (isDark ? C.textPrimary : Colors.black87),
            decoration: task.isDone ? TextDecoration.lineThrough : null,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            PriorityBadge(value: task.priority),
            if (task.dueDate != null) ...[
              const SizedBox(width: 8),
              Icon(Icons.schedule, size: 12, color: isOverdue ? C.red : C.textSecondary),
              const SizedBox(width: 4),
              Text(
                fmt.format(task.dueDate!),
                style: TextStyle(fontSize: 11, color: isOverdue ? C.red : C.textSecondary),
              ),
            ],
            if (task.fileName != null) ...[
              const SizedBox(width: 8),
              const Icon(Icons.attach_file, size: 12, color: C.textSecondary),
            ],
          ],
        ),
      ],
    );
  }

  bool get _isOverdue {
    if (task.dueDate == null || task.isDone) return false;
    return task.dueDate!.isBefore(DateTime.now());
  }
}

class _Actions extends StatelessWidget {
  final Task task;
  final VoidCallback? onToggle;

  const _Actions({required this.task, this.onToggle});

  @override
  Widget build(BuildContext ctx) {
    return Checkbox(
      value: task.isDone,
      onChanged: (_) => onToggle?.call(),
      activeColor: C.green,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}