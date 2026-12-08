import '../../core/constants/athkar.dart';
import '../entities/tasbeeh_state.dart';

class StepResult {
  final TasbeehState state;
  final bool goalReached;
  const StepResult(this.state, this.goalReached);
}

/// Pure counting logic (no Flutter, no I/O) so it is trivially testable.
class TasbeehEngine {
  static TasbeehState initial() => TasbeehState(
      dhikrId: 0, count: 0, goal: kAthkar.first.defaultGoal, rounds: 0);

  static StepResult increment(TasbeehState s, {bool autoNext = false}) {
    final next = s.count + 1;
    if (next < s.goal) return StepResult(s.copyWith(count: next), false);

    if (autoNext) {
      final nid = (s.dhikrId + 1) % kAthkar.length;
      return StepResult(
          TasbeehState(
              dhikrId: nid,
              count: 0,
              goal: kAthkar[nid].defaultGoal,
              rounds: s.rounds),
          true);
    }
    return StepResult(s.copyWith(count: 0, rounds: s.rounds + 1), true);
  }

  static TasbeehState reset(TasbeehState s) => s.copyWith(count: 0, rounds: 0);

  static TasbeehState changeDhikr(TasbeehState s, int id) => TasbeehState(
      dhikrId: id, count: 0, goal: kAthkar[id].defaultGoal, rounds: 0);

  static TasbeehState setGoal(TasbeehState s, int goal) {
    final g = goal < 1 ? 1 : goal;
    return s.copyWith(goal: g, count: s.count >= g ? 0 : s.count);
  }
}
