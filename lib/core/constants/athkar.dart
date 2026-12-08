import '../../domain/entities/dhikr.dart';

/// Built-in adhkar. The list index is the dhikr id stored in the database.
const List<Dhikr> kAthkar = [
  Dhikr(id: 0, ar: 'سُبْحَانَ اللّٰه', en: 'SubhanAllah', defaultGoal: 33),
  Dhikr(id: 1, ar: 'الْحَمْدُ لِلّٰه', en: 'Alhamdulillah', defaultGoal: 33),
  Dhikr(id: 2, ar: 'اللّٰهُ أَكْبَر', en: 'Allahu Akbar', defaultGoal: 34),
  Dhikr(id: 3, ar: 'لَا إِلٰهَ إِلَّا اللّٰه', en: 'La ilaha illa Allah', defaultGoal: 100),
  Dhikr(id: 4, ar: 'أَسْتَغْفِرُ اللّٰه', en: 'Astaghfirullah', defaultGoal: 100),
  Dhikr(id: 5, ar: 'اللّٰهُمَّ صَلِّ عَلَى مُحَمَّد', en: 'Salawat on the Prophet', defaultGoal: 100),
  Dhikr(id: 6, ar: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللّٰه', en: 'La hawla wa la quwwata illa billah', defaultGoal: 100),
  Dhikr(id: 7, ar: 'سُبْحَانَ اللّٰهِ وَبِحَمْدِه', en: 'SubhanAllahi wa bihamdihi', defaultGoal: 100),
];

const List<int> kGoalPresets = [33, 34, 99, 100, 500, 1000];
