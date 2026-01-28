import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taskflow/core/l10n/app_loc.dart';
import '../../core/theme/colors.dart';
import '../../shared/widgets/card.dart';
import '../../shared/widgets/loading.dart';
import '../../shared/widgets/btn.dart';
import '../../core/router/router.dart';
import 'home_ctrl.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext ctx, WidgetRef ref) {
    final l = L.of(ctx)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l.appTitle,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(quoteProv);
          ref.invalidate(statsProv);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _QuoteCard(),
            const SizedBox(height: 16),
            _StatsSection(),
            const SizedBox(height: 16),
            _QuickActions(),
          ],
        ),
      ),
    );
  }
}

class _QuoteCard extends ConsumerWidget {
  @override
  Widget build(BuildContext ctx, WidgetRef ref) {
    final l = L.of(ctx)!;
    final state = ref.watch(quoteProv);
    final isDark = Theme.of(ctx).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? C.bgCard : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? C.border : Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.format_quote, color: C.accent),
              const SizedBox(width: 8),
              Text(
                l.quoteOfDay,
                style: TextStyle(
                  color: C.accent,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          state.when(
            data: (q) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '"${q.text}"',
                  style: TextStyle(
                    fontSize: 15,
                    fontStyle: FontStyle.italic,
                    color: isDark ? C.textPrimary : Colors.black87,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '— ${q.author}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: C.textSecondary,
                  ),
                ),
              ],
            ),
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(color: C.accent),
              ),
            ),
            error: (e, _) => Row(
              children: [
                Expanded(
                  child: Text(l.error, style: const TextStyle(color: C.red)),
                ),
                BtnIcon(
                  icon: Icons.refresh,
                  onTap: () => ref.invalidate(quoteProv),
                  color: C.accent,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsSection extends ConsumerWidget {
  @override
  Widget build(BuildContext ctx, WidgetRef ref) {
    final l = L.of(ctx)!;
    final state = ref.watch(statsProv);

    return state.when(
      data: (s) => Row(
        children: [
          Expanded(
            child: StatCard(
              title: l.total,
              value: '${s.total}',
              icon: Icons.assignment,
              color: C.blue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: StatCard(
              title: l.completed,
              value: '${s.done}',
              icon: Icons.check_circle,
              color: C.green,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: StatCard(
              title: l.pending,
              value: '${s.pending}',
              icon: Icons.pending,
              color: C.orange,
            ),
          ),
        ],
      ),
      loading: () => const Center(
        child: CircularProgressIndicator(color: C.accent),
      ),
      error: (e, _) => ErrorView(
        message: e.toString(),
        onRetry: () => ref.invalidate(statsProv),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    final l = L.of(ctx)!;
    final isDark = Theme.of(ctx).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? C.bgCard : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? C.border : Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.getStarted,
            style: const TextStyle(fontSize: 13, color: C.textSecondary),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Btn(
                  text: l.addTask,
                  icon: Icons.add,
                  onTap: () => ctx.push(Routes.taskAdd),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Btn(
                  text: l.addProject,
                  icon: Icons.folder_open,
                  outline: true,
                  onTap: () => ctx.push(Routes.projectAdd),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
