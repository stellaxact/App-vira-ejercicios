import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/local_store.dart';
import '../../../core/services/local_store_provider.dart';

String _dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class WaterNotifier extends StateNotifier<int> {
  WaterNotifier(this._store) : super(_read(_store));
  final LocalStore _store;

  static int _read(LocalStore store) {
    final map = store.readJson(LocalStore.kWaterMl) ?? {};
    final key = _dateKey(DateTime.now());
    return (map[key] as num?)?.toInt() ?? 0;
  }

  Future<void> add(int ml) async {
    if (ml <= 0) return;
    final map = _store.readJson(LocalStore.kWaterMl) ?? {};
    final key = _dateKey(DateTime.now());
    final next = (map[key] as num?)?.toInt() ?? 0;
    final updated = next + ml;
    map[key] = updated;
    state = updated;
    await _store.saveJson(LocalStore.kWaterMl, Map<String, dynamic>.from(map));
  }

  Future<void> resetToday() async {
    final map = _store.readJson(LocalStore.kWaterMl) ?? {};
    map[_dateKey(DateTime.now())] = 0;
    state = 0;
    await _store.saveJson(LocalStore.kWaterMl, Map<String, dynamic>.from(map));
  }
}

final waterProvider = StateNotifierProvider<WaterNotifier, int>((ref) {
  return WaterNotifier(ref.watch(localStoreProvider));
});

class MealEntry {
  const MealEntry({
    required this.id,
    required this.dateKey,
    required this.mealType,
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });
  final String id;
  final String dateKey;
  final String mealType;
  final String name;
  final int calories;
  final double protein;
  final double carbs;
  final double fat;

  Map<String, dynamic> toMap() => {
    'id': id,
    'dateKey': dateKey,
    'mealType': mealType,
    'name': name,
    'calories': calories,
    'protein': protein,
    'carbs': carbs,
    'fat': fat,
  };
  factory MealEntry.fromMap(Map<String, dynamic> m) => MealEntry(
    id: m['id'] as String,
    dateKey: m['dateKey'] as String,
    mealType: (m['mealType'] as String?) ?? 'Comida',
    name: (m['name'] as String?) ?? '',
    calories: (m['calories'] as num?)?.toInt() ?? 0,
    protein: (m['protein'] as num?)?.toDouble() ?? 0,
    carbs: (m['carbs'] as num?)?.toDouble() ?? 0,
    fat: (m['fat'] as num?)?.toDouble() ?? 0,
  );
}

class MealLogNotifier extends StateNotifier<List<MealEntry>> {
  MealLogNotifier(this._store)
    : super(
        _store
            .readJsonList(LocalStore.kMealEntries)
            .map(MealEntry.fromMap)
            .toList(),
      );
  final LocalStore _store;

  Future<void> add(MealEntry entry) async {
    final next = [entry, ...state];
    state = next;
    await _store.saveJsonList(
      LocalStore.kMealEntries,
      next.map((e) => e.toMap()).toList(),
    );
  }

  Future<void> remove(String id) async {
    final next = state.where((e) => e.id != id).toList();
    state = next;
    await _store.saveJsonList(
      LocalStore.kMealEntries,
      next.map((e) => e.toMap()).toList(),
    );
  }
}

final mealLogProvider = StateNotifierProvider<MealLogNotifier, List<MealEntry>>(
  (ref) {
    return MealLogNotifier(ref.watch(localStoreProvider));
  },
);

final todayMealsProvider = Provider<List<MealEntry>>((ref) {
  final all = ref.watch(mealLogProvider);
  final key = _dateKey(DateTime.now());
  return all.where((e) => e.dateKey == key).toList();
});
