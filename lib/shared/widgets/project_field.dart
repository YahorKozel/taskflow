import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow/core/l10n/app_loc.dart';
import '../../data/models/project.dart';
import '../../features/projects/project_ctrl.dart';

class ProjectField extends ConsumerWidget {
  final String? value;
  final ValueChanged<String?> onChanged;
  final String? label;

  const ProjectField({
    super.key,
    this.value,
    required this.onChanged,
    this.label,
  });

  @override
  Widget build(BuildContext ctx, WidgetRef ref) {
    final l = L.of(ctx)!;
    final state = ref.watch(projectListProv);

    return state.when(
      data: (projects) => _build(ctx, l, projects),
      loading: () => const LinearProgressIndicator(),
      error: (_, __) => Text(l.error),
    );
  }

  Widget _build(BuildContext ctx, L l, List<Project> projects) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label ?? l.project,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          value: value,
          isExpanded: true,
          isDense: true,
          hint: Text(l.none),
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text(l.none),
            ),
            ...projects.map((p) {
              return DropdownMenuItem<String?>(
                value: p.id,
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Color(p.color),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        p.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}
