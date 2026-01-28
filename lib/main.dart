import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app.dart';
import 'data/sources/local/db.dart';
import 'shared/providers/prefs_prov.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initDb();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        prefsProv.overrideWithValue(PrefsService(prefs)),
      ],
      child: const App(),
    ),
  );
}
