import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masbaha/domain/entities/tasbeeh_state.dart';
import 'package:masbaha/presentation/controllers/providers.dart';
import '../helpers/fake_repository.dart';

ProviderContainer make(FakeRepository repo) {
  final c = ProviderContainer(
      overrides: [repositoryProvider.overrideWithValue(repo)]);
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('taps are persisted on flush (state + daily stats)', () async {
    final repo = FakeRepository();
    final c = make(repo);
    final ctl = c.read(tasbeehProvider.notifier);
    for (var i = 0; i < 5; i++) {
      ctl.tap();
    }
    await ctl.flush();
    expect(repo.saved!.count, 5);
    expect((await repo.lastDays(1)).single.count, 5);
  });

  test('session is restored from storage', () async {
    final repo = FakeRepository()
      ..saved = const TasbeehState(dhikrId: 2, count: 12, goal: 34, rounds: 3);
    final c = make(repo);
    c.read(tasbeehProvider);
    await Future<void>.delayed(Duration.zero);
    final s = c.read(tasbeehProvider);
    expect(s.dhikrId, 2);
    expect(s.count, 12);
    expect(s.rounds, 3);
  });

  test('failed write keeps pending deltas for retry', () async {
    final repo = FakeRepository()..failWrites = true;
    final c = make(repo);
    final ctl = c.read(tasbeehProvider.notifier);
    ctl.tap();
    ctl.tap();
    await ctl.flush();
    expect(repo.daily, isEmpty);
    repo.failWrites = false;
    await ctl.flush();
    expect((await repo.lastDays(1)).single.count, 2);
  });

  test('change dhikr and reset', () async {
    final c = make(FakeRepository());
    final ctl = c.read(tasbeehProvider.notifier);
    ctl.tap();
    ctl.changeDhikr(4);
    expect(c.read(tasbeehProvider).dhikrId, 4);
    expect(c.read(tasbeehProvider).count, 0);
    ctl.tap();
    ctl.reset();
    expect(c.read(tasbeehProvider).count, 0);
    await ctl.flush();
  });

  test('auto-next setting is honoured', () async {
    final c = make(FakeRepository());
    c.read(settingsProvider.notifier).setAutoNext(true);
    final ctl = c.read(tasbeehProvider.notifier);
    ctl.setGoal(2);
    ctl.tap();
    expect(ctl.tap(), true);
    expect(c.read(tasbeehProvider).dhikrId, 1);
    await ctl.flush();
  });

  test('settings persist', () async {
    final repo = FakeRepository();
    final c = make(repo);
    c.read(settingsProvider.notifier)
      ..setLocale('en')
      ..setBead(2)
      ..setHaptics(false);
    await Future<void>.delayed(Duration.zero);
    expect(repo.settings['locale'], 'en');
    expect(repo.settings['bead'], '2');
    expect(repo.settings['haptics'], '0');
  });
}
