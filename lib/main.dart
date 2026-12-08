import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'data/database/app_database.dart';
import 'data/repositories/tasbeeh_repository_impl.dart';
import 'presentation/controllers/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  final db = await AppDatabase.open();
  runApp(ProviderScope(
    overrides: [repositoryProvider.overrideWithValue(TasbeehRepositoryImpl(db))],
    child: const MasbahatiApp(),
  ));
}
