import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/local_store.dart';
import '../../../core/services/local_store_provider.dart';
import '../../../shared/models/workout.dart';

final workoutHistoryProvider =
    StateNotifierProvider<WorkoutHistoryNotifier, List<WorkoutSession>>((ref) {
      final store = ref.watch(localStoreProvider);
      return WorkoutHistoryNotifier(store);
    });

class WorkoutHistoryNotifier extends StateNotifier<List<WorkoutSession>> {
  WorkoutHistoryNotifier(this._store)
    : super(
        _store
            .readJsonList(LocalStore.kWorkoutSessions)
            .map(WorkoutSession.fromMap)
            .toList()
          ..sort((a, b) => b.startedAt.compareTo(a.startedAt)),
      );
  final LocalStore _store;

  Future<void> addSession(WorkoutSession session) async {
    if (state.any((existing) => existing.id == session.id)) return;
    final next = [session, ...state];
    await _store.saveJsonList(
      LocalStore.kWorkoutSessions,
      next.map((e) => e.toMap()).toList(),
    );
    state = next;
  }
}

final xpProvider = Provider<int>((ref) {
  final store = ref.watch(localStoreProvider);
  // watch history to refresh
  ref.watch(workoutHistoryProvider);
  return store.readInt(LocalStore.kXP, 0);
});

final streakProvider = Provider<int>((ref) {
  final store = ref.watch(localStoreProvider);
  ref.watch(workoutHistoryProvider);
  // La racha solo sigue viva si hubo actividad hoy o ayer.
  String key(DateTime d) => '${d.year}-${d.month}-${d.day}';
  final now = DateTime.now();
  final last = store.readString(LocalStore.kLastActiveDate);
  if (last != key(now) &&
      last != key(now.subtract(const Duration(days: 1)))) {
    return 0;
  }
  return store.readInt(LocalStore.kStreak, 0);
});
