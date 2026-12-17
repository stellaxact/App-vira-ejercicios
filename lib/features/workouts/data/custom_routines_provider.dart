import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/local_store.dart';
import '../../../core/services/local_store_provider.dart';
import '../../../shared/models/workout.dart';

final customRoutinesProvider =
    StateNotifierProvider<CustomRoutinesNotifier, List<WorkoutRoutine>>((ref) {
      final store = ref.watch(localStoreProvider);
      return CustomRoutinesNotifier(store);
    });

class CustomRoutinesNotifier extends StateNotifier<List<WorkoutRoutine>> {
  CustomRoutinesNotifier(this._store)
    : super(
        _store
            .readJsonList(LocalStore.kCustomRoutines)
            .map(WorkoutRoutine.fromMap)
            .toList(),
      );

  final LocalStore _store;

  Future<void> save(WorkoutRoutine routine) async {
    final next = [...state.where((r) => r.id != routine.id), routine];
    await _store.saveJsonList(
      LocalStore.kCustomRoutines,
      next.map((e) => e.toMap()).toList(),
    );
    state = next;
  }

  Future<void> delete(String id) async {
    final next = state.where((r) => r.id != id).toList();
    await _store.saveJsonList(
      LocalStore.kCustomRoutines,
      next.map((e) => e.toMap()).toList(),
    );
    state = next;
  }
}
