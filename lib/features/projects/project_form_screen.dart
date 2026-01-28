import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taskflow/core/l10n/app_loc.dart';
import '../../core/theme/colors.dart';
import '../../shared/widgets/input.dart';
import '../../shared/widgets/color_field.dart';
import '../../shared/widgets/btn.dart';
import '../../shared/widgets/loading.dart';
import 'project_ctrl.dart';

class ProjectFormScreen extends ConsumerStatefulWidget {
  final String? id;

  const ProjectFormScreen({super.key, this.id});

  @override
  ConsumerState<ProjectFormScreen> createState() => _ProjectFormState();
}

class _ProjectFormState extends ConsumerState<ProjectFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  int _color = 0xFF6366F1;
  bool _loading = false;

  bool get _isEdit => widget.id != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) _load();
  }

  Future<void> _load() async {
    final project = await ref.read(projectProv(widget.id!).future);
    if (project != null && mounted) {
      setState(() {
        _nameCtrl.text = project.name;
        _descCtrl.text = project.desc ?? '';
        _color = project.color;
      });
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final ctrl = ref.read(projectCtrlProv);

      if (_isEdit) {
        final project = await ref.read(projectProv(widget.id!).future);
        if (project != null) {
          final updated = project.copyWith(
            name: _nameCtrl.text.trim(),
            desc: _descCtrl.text.trim(),
            color: _color,
          );
          await ctrl.update(updated);
        }
      } else {
        await ctrl.create(
          name: _nameCtrl.text.trim(),
          desc: _descCtrl.text.trim(),
          color: _color,
        );
      }

      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext ctx) {
    final l = L.of(ctx)!;
    final isDark = Theme.of(ctx).brightness == Brightness.dark;

    if (_isEdit) {
      final state = ref.watch(projectProv(widget.id!));
      if (state.isLoading) return const Scaffold(body: Loading());
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit ? l.editProject : l.addProject,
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
                    ctrl: _nameCtrl,
                    label: l.name,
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
                  ColorField(
                    value: _color,
                    onChanged: (v) => setState(() => _color = v),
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
