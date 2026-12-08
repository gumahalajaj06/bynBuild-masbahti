import 'package:flutter_test/flutter_test.dart';
import 'package:masbaha/core/constants/athkar.dart';
import 'package:masbaha/domain/entities/tasbeeh_state.dart';
import 'package:masbaha/domain/usecases/tasbeeh_engine.dart';

void main() {
  test('increment increases count', () {
    final r = TasbeehEngine.increment(TasbeehEngine.initial());
    expect(r.state.count, 1);
    expect(r.goalReached, false);
  });

  test('goal reached resets count and adds a round', () {
    const s = TasbeehState(dhikrId: 0, count: 32, goal: 33, rounds: 0);
    final r = TasbeehEngine.increment(s);
    expect(r.goalReached, true);
    expect(r.state.count, 0);
    expect(r.state.rounds, 1);
    expect(r.state.dhikrId, 0);
  });

  test('auto-next moves to next dhikr with its default goal', () {
    const s = TasbeehState(dhikrId: 0, count: 32, goal: 33);
    final r = TasbeehEngine.increment(s, autoNext: true);
    expect(r.state.dhikrId, 1);
    expect(r.state.count, 0);
    expect(r.state.goal, kAthkar[1].defaultGoal);
  });

  test('auto-next wraps after last dhikr', () {
    final last = kAthkar.length - 1;
    final s = TasbeehState(dhikrId: last, count: 99, goal: 100);
    expect(TasbeehEngine.increment(s, autoNext: true).state.dhikrId, 0);
  });

  test('changeDhikr, setGoal and reset', () {
    var s = TasbeehEngine.changeDhikr(TasbeehEngine.initial(), 3);
    expect(s.goal, 100);
    s = TasbeehEngine.setGoal(s.copyWith(count: 50), 33);
    expect(s.goal, 33);
    expect(s.count, 0); // count >= new goal is reset
    expect(TasbeehEngine.setGoal(s, 0).goal, 1);
    expect(TasbeehEngine.reset(s.copyWith(count: 5, rounds: 2)).count, 0);
  });
}
