import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/home/home_screen.dart';
import '../../features/tasks/task_list_screen.dart';
import '../../features/tasks/task_form_screen.dart';
import '../../features/projects/project_list_screen.dart';
import '../../features/projects/project_form_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../shared/widgets/shell.dart';

final routerProv = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      ShellRoute(
        builder: (ctx, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            name: 'home',
            pageBuilder: (ctx, state) => NoTransitionPage(
              key: state.pageKey,
              child: const HomeScreen(),
            ),
          ),
          GoRoute(
            path: '/tasks',
            name: 'tasks',
            pageBuilder: (ctx, state) => NoTransitionPage(
              key: state.pageKey,
              child: const TaskListScreen(),
            ),
            routes: [
              GoRoute(
                path: 'add',
                name: 'taskAdd',
                builder: (ctx, state) => const TaskFormScreen(),
              ),
              GoRoute(
                path: 'edit/:id',
                name: 'taskEdit',
                builder: (ctx, state) => TaskFormScreen(
                  id: state.pathParameters['id'],
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/projects',
            name: 'projects',
            pageBuilder: (ctx, state) => NoTransitionPage(
              key: state.pageKey,
              child: const ProjectListScreen(),
            ),
            routes: [
              GoRoute(
                path: 'add',
                name: 'projectAdd',
                builder: (ctx, state) => const ProjectFormScreen(),
              ),
              GoRoute(
                path: 'edit/:id',
                name: 'projectEdit',
                builder: (ctx, state) => ProjectFormScreen(
                  id: state.pathParameters['id'],
                ),
              ),
              GoRoute(
                path: ':id/tasks',
                name: 'projectTasks',
                builder: (ctx, state) => TaskListScreen(
                  projectId: state.pathParameters['id'],
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/settings',
            name: 'settings',
            pageBuilder: (ctx, state) => NoTransitionPage(
              key: state.pageKey,
              child: const SettingsScreen(),
            ),
          ),
        ],
      ),
    ],
  );
});

class Routes {
  Routes._();
  static const home = '/home';
  static const tasks = '/tasks';
  static const taskAdd = '/tasks/add';
  static String taskEdit(String id) => '/tasks/edit/$id';
  static const projects = '/projects';
  static const projectAdd = '/projects/add';
  static String projectEdit(String id) => '/projects/edit/$id';
  static String projectTasks(String id) => '/projects/$id/tasks';
  static const settings = '/settings';
}
