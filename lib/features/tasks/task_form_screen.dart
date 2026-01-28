import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import 'package:taskflow/core/l10n/app_loc.dart';
import '../../core/theme/colors.dart';
import '../../shared/widgets/input.dart';
import '../../shared/widgets/date_field.dart';
import '../../shared/widgets/file_field.dart';
import '../../shared/widgets/priority_field.dart';
import '../../shared/widgets/project_field.dart';
import '../../shared/widgets/btn.dart';
import '../../shared/widgets/loading.dart';
import 'task_ctrl.dart';

class TaskFormScreen extends ConsumerStatefulWidget {
  final String? id;

  const TaskFormScreen({super.key, this.id});

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormState();
}

class _TaskFormState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  int _priority = 0;
  DateTime? _dueDate;
  String? _projectId;
  String? _filePath;
  String? _fileName;
  bool _loading = false;

  bool get _isEdit => widget.id != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) _load();
  }

  Future<void> _load() async {
    final task = await ref.read(taskProv(widget.id!).future);
    if (task != null && mounted) {
      setState(() {
        _titleCtrl.text = task.title;
        _descCtrl.text = task.desc ?? '';
        _priority = task.priority;
        _dueDate = task.dueDate;
        _projectId = task.projectId;
        _filePath = task.filePath;
        _fileName = task.fileName;
      });
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final ctrl = ref.read(taskCtrlProv);
      
      if (_isEdit) {
        final task = await ref.read(taskProv(widget.id!).future);
        if (task != null) {
          final updated = task.copyWith(
            title: _titleCtrl.text.trim(),
            desc: _descCtrl.text.trim(),
            priority: _priority,
            dueDate: _dueDate,
            projectId: _projectId,
            filePath: _filePath,
            fileName: _fileName,
          );
          await ctrl.update(updated);
        }
      } else {
        await ctrl.create(
          title: _titleCtrl.text.trim(),
          desc: _descCtrl.text.trim(),
          priority: _priority,
          dueDate: _dueDate,
          projectId: _projectId,
          filePath: _filePath,
          fileName: _fileName,
        );
      }

      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onFilePick(PlatformFile? file) {
    setState(() {
      _filePath = file?.path;
      _fileName = file?.name;
    });
  }

  @override
  Widget build(BuildContext ctx) {
    final l = L.of(ctx)!;
    final isDark = Theme.of(ctx).brightness == Brightness.dark;

    if (_isEdit) {
      final state = ref.watch(taskProv(widget.id!));
      if (state.isLoading) return const Scaffold(body: Loading());
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit ? l.editTask : l.addTask,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? C.bgCard : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? C.border : Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  Input(
                    ctrl: _titleCtrl,
                    label: l.title,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return l.required;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  InputArea(
                    ctrl: _descCtrl,
                    label: l.desc,
                  ),
                  const SizedBox(height: 16),
                  PriorityField(
                    value: _priority,
                    onChanged: (v) => setState(() => _priority = v),
                  ),
                  const SizedBox(height: 16),
                  DateField(
                    value: _dueDate,
                    onChanged: (v) => setState(() => _dueDate = v),
                  ),
                  const SizedBox(height: 16),
                  ProjectField(
                    value: _projectId,
                    onChanged: (v) => setState(() => _projectId = v),
                  ),
                  const SizedBox(height: 16),
                  FileField(
                    fileName: _fileName,
                    filePath: _filePath,
                    onChanged: _onFilePick,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Btn(
                    text: l.cancel,
                    secondary: true,
                    onTap: () => ctx.pop(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Btn(
                    text: l.save,
                    loading: _loading,
                    onTap: _save,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
