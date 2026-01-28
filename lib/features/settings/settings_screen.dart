import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow/core/l10n/app_loc.dart';
import '../../core/theme/colors.dart';
import '../../shared/providers/theme_prov.dart';
import '../../shared/providers/locale_prov.dart';
import '../../data/sources/remote/sync_service.dart';
import '../tasks/task_ctrl.dart';
import '../projects/project_ctrl.dart';
import '../home/home_ctrl.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _syncing = false;

  Future<void> _sync() async {
    if (_syncing) return;

    setState(() => _syncing = true);

    try {
      final syncService = ref.read(syncServiceProv);
      final result = await syncService.sync();

      if (mounted) {
        ref.invalidate(taskListProv);
        ref.invalidate(filteredTasksProv);
        ref.invalidate(projectListProv);
        ref.invalidate(statsProv);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            backgroundColor: result.isSuccess ? C.green : C.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  @override
  Widget build(BuildContext ctx) {
    final l = L.of(ctx)!;
    final isDark = ref.watch(themeProv) == ThemeMode.dark;
    final locale = ref.watch(localeProv);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.settings, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Section(
            title: l.general,
            children: [
              _SettingTile(
                icon: isDark ? Icons.dark_mode : Icons.light_mode,
                iconColor: C.orange,
                title: l.darkMode,
                subtitle: l.theme,
                trailing: Switch(
                  value: isDark,
                  onChanged: (_) => ref.read(themeProv.notifier).toggle(),
                  activeColor: C.orange,
                ),
              ),
              const _Divider(),
              _SettingTile(
                icon: Icons.language,
                iconColor: C.blue,
                title: l.language,
                subtitle: locale.languageCode == 'en' ? l.english : l.polish,
                trailing: const Icon(Icons.chevron_right, color: C.textSecondary),
                onTap: () => _showLangDialog(ctx, ref, l, locale),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _Section(
            title: l.syncData,
            children: [
              _SettingTile(
                icon: Icons.cloud_sync,
                iconColor: C.green,
                title: l.sync,
                subtitle: 'taskflow.arseni-lab.com',
                trailing: _syncing
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_right, color: C.textSecondary),
                onTap: _syncing ? null : _sync,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _Section(
            title: l.appTitle,
            children: [
              _SettingTile(
                icon: Icons.info_outline,
                iconColor: C.purple,
                title: l.version,
                subtitle: '1.0.0',
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showLangDialog(BuildContext ctx, WidgetRef ref, L l, Locale current) {
    final isDark = Theme.of(ctx).brightness == Brightness.dark;
    showDialog(
      context: ctx,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: isDark ? C.bgCard : null,
        title: Text(l.language),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: supportedLocales.map((loc) {
            final isSelected = loc.languageCode == current.languageCode;
            return ListTile(
              leading: isSelected
                  ? const Icon(Icons.check, color: C.green)
                  : const SizedBox(width: 24),
              title: Text(
                loc.languageCode == 'en' ? l.english : l.polish,
                style: TextStyle(
                  color: isSelected ? C.accent : null,
                  fontWeight: isSelected ? FontWeight.w600 : null,
                ),
              ),
              onTap: () {
                Navigator.of(dialogCtx).pop();
                ref.read(localeProv.notifier).set(loc);
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Section({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext ctx) {
    final isDark = Theme.of(ctx).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: C.accent,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: isDark ? C.bgCard : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isDark ? C.border : Colors.grey.shade300),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext ctx) {
    final isDark = Theme.of(ctx).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isDark ? C.textPrimary : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: C.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext ctx) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Divider(height: 1, color: C.border),
    );
  }
}
