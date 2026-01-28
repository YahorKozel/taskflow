import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taskflow/core/l10n/app_loc.dart';
import '../../core/router/router.dart';
import '../../core/theme/colors.dart';
import '../../data/models/project.dart';
import '../../shared/widgets/empty.dart';
import '../../shared/widgets/loading.dart';
import '../../shared/widgets/btn.dart';
import 'project_ctrl.dart';

class ProjectListScreen extends ConsumerWidget {
  const ProjectListScreen({super.key});

  @override
  Widget build(BuildContext ctx, WidgetRef ref) {
    final l = L.of(ctx)!;
    final state = ref.watch(projectListProv);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.projects, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: state.when(
        data: (projects) => projects.isEmpty
            ? Empty(
                icon: Icons.folder_outlined,
                title: l.noProjects,
              )
            : _ProjectList(projects: projects),
        loading: () => const Loading(),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(projectListProv),
        ),
      ),
      floatingActionButton: BtnFloat(
        icon: Icons.add,
        onTap: () => ctx.push(Routes.projectAdd),
        tooltip: l.addProject,
      ),
    );
  }
}

class _ProjectList extends StatelessWidget {
  final List<Project> projects;

  const _ProjectList({required this.projects});

  @override
  Widget build(BuildContext ctx) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: projects.length,
      itemBuilder: (_, i) => _ProjectTile(project: projects[i]),
    );
  }
}

class _ProjectTile extends ConsumerWidget {
  final Project project;

  const _ProjectTile({required this.project});

  @override
  Widget build(BuildContext ctx, WidgetRef ref) {
    final l = L.of(ctx)!;
    final isDark = Theme.of(ctx).brightness == Brightness.dark;
    final ctrl = ref.read(projectCtrlProv);
    final countState = ref.watch(projectTaskCountProv(project.id));
    final c = Color(project.color);

    return Dismissible(
      key: Key(project.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: C.red,
          borderRadius: BorderRadius.circular(C.radiusOuter),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) => _confirmDel(ctx, l),
      onDismissed: (_) => ctrl.del(project.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isDark ? C.bgCard : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? C.border : Colors.grey.shade300),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => ctx.push(Routes.projectTasks(project.id)),
            onLongPress: () => ctx.push(Routes.projectEdit(project.id)),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: c.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(C.radiusInner),
                    ),
                    child: Icon(Icons.folder, color: c, size: 26),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isDark ? C.textPrimary : Colors.black87,
                          ),
                        ),
                        if (project.desc != null && project.desc!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            project.desc!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              color: C.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  countState.when(
                    data: (cnt) => _Progress(cnt: cnt, color: c),
                    loading: () => const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmDel(BuildContext ctx, L l) async {
    final isDark = Theme.of(ctx).brightness == Brightness.dark;
    final res = await showDialog<bool>(
      context: ctx,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: isDark ? C.bgCard : null,
        title: Text(l.delete),
        content: Text(l.confirmDel),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: Text(l.no),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: C.red),
            child: Text(l.yes),
          ),
        ],
      ),
    );
    return res ?? false;
  }
}

class _Progress extends StatelessWidget {
  final ProjectTaskCount cnt;
  final Color color;

  const _Progress({required this.cnt, required this.color});

  @override
  Widget build(BuildContext ctx) {
    final isDark = Theme.of(ctx).brightness == Brightness.dark;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '${cnt.done}/${cnt.total}',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: isDark ? C.textPrimary : Colors.black87,
          ),
        ),
        const SizedBox(height: 6),
        if (cnt.total > 0)
          SizedBox(
            width: 60,
            height: 6,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: cnt.done / cnt.total,
                backgroundColor: isDark ? C.bgCardHover : Colors.grey.shade200,
                color: color,
              ),
            ),
          ),
      ],
    );
  }
}
