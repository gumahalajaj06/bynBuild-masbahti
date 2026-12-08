import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masbaha/app/app.dart';
import 'package:masbaha/presentation/controllers/providers.dart';
import '../helpers/fake_repository.dart';

Future<void> pumpApp(WidgetTester t, FakeRepository repo) async {
  t.view.physicalSize = const Size(1080, 2200);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(ProviderScope(
    overrides: [repositoryProvider.overrideWithValue(repo)],
    child: const MasbahatiApp(),
  ));
  await t.pump(const Duration(milliseconds: 50));
}

void main() {
  testWidgets('tapping the tasbeeh button increments the counter', (t) async {
    await pumpApp(t, FakeRepository());
    expect(find.text('0'), findsOneWidget);
    await t.tap(find.byKey(const Key('tap_button')));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('1'), findsOneWidget);
    await t.pump(const Duration(seconds: 1)); // flush debounce timer
  });

  testWidgets('bottom navigation opens settings', (t) async {
    await pumpApp(t, FakeRepository());
    expect(find.byType(NavigationBar), findsOneWidget);
    await t.tap(find.byIcon(Icons.settings_rounded));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('المظهر'), findsOneWidget);
    expect(find.byType(Switch), findsWidgets);
  });

  testWidgets('iOS uses Cupertino tab scaffold', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await pumpApp(t, FakeRepository());
    expect(find.byType(CupertinoTabScaffold), findsOneWidget);
    expect(find.byType(CupertinoTabBar), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('goal reached increments rounds', (t) async {
    final repo = FakeRepository();
    await pumpApp(t, repo);
    final c = ProviderScope.containerOf(t.element(find.byType(MasbahatiApp)));
    c.read(tasbeehProvider.notifier).setGoal(2);
    await t.tap(find.byKey(const Key('tap_button')));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byKey(const Key('tap_button')));
    await t.pump(const Duration(milliseconds: 300));
    expect(c.read(tasbeehProvider).rounds, 1);
    await t.pump(const Duration(seconds: 1));
  });
}
