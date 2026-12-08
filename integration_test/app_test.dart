import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:masbaha/app/app.dart';
import 'package:masbaha/data/database/app_database.dart';
import 'package:masbaha/data/repositories/tasbeeh_repository_impl.dart';
import 'package:masbaha/presentation/controllers/providers.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('count survives an app restart', (t) async {
    final path = p.join(await getDatabasesPath(), 'it_test.db');
    await deleteDatabase(path);

    Future<void> launch() async {
      final db = await AppDatabase.open(pathOverride: path);
      await t.pumpWidget(ProviderScope(
        overrides: [repositoryProvider.overrideWithValue(TasbeehRepositoryImpl(db))],
        child: const MasbahatiApp(),
      ));
      await t.pumpAndSettle(const Duration(milliseconds: 300));
    }

    await launch();
    for (var i = 0; i < 3; i++) {
      await t.tap(find.byKey(const Key('tap_button')));
      await t.pump(const Duration(milliseconds: 250));
    }
    expect(find.byKey(const Key('counter_text')), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    await t.pump(const Duration(seconds: 1)); // debounce flush

    // "Close" the app, then reopen with a fresh provider tree on the same DB.
    await t.pumpWidget(const SizedBox());
    await launch();
    expect(find.text('3'), findsOneWidget);
  });
}
