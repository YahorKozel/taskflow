import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:taskflow/core/l10n/app_loc.dart';
import 'core/theme/theme.dart';
import 'core/router/router.dart';
import 'shared/providers/theme_prov.dart';
import 'shared/providers/locale_prov.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext ctx, WidgetRef ref) {
    final router = ref.read(routerProv);
    final themeMode = ref.watch(themeProv);
    final locale = ref.watch(localeProv);

    return MaterialApp.router(
      key: const ValueKey('app'),
      title: 'TaskFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: supportedLocales,
      localizationsDelegates: const [
        L.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    );
  }
}
