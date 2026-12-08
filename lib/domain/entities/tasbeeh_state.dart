class TasbeehState {
  final int dhikrId;
  final int count;
  final int goal;
  final int rounds;
  const TasbeehState(
      {required this.dhikrId,
      required this.count,
      required this.goal,
      this.rounds = 0});

  TasbeehState copyWith({int? dhikrId, int? count, int? goal, int? rounds}) =>
      TasbeehState(
        dhikrId: dhikrId ?? this.dhikrId,
        count: count ?? this.count,
        goal: goal ?? this.goal,
        rounds: rounds ?? this.rounds,
      );

  @override
  bool operator ==(Object o) =>
      o is TasbeehState &&
      o.dhikrId == dhikrId &&
      o.count == count &&
      o.goal == goal &&
      o.rounds == rounds;

  @override
  int get hashCode => Object.hash(dhikrId, count, goal, rounds);
}
