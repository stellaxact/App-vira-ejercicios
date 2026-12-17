import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vyro/core/services/local_store.dart';
import 'package:vyro/core/services/repositories/profile_repository.dart';
import 'package:vyro/core/theme/theme_controller.dart';
import 'package:vyro/features/workouts/data/workout_history_provider.dart';
import 'package:vyro/features/exercises/data/exercise_seed.dart';
import 'package:vyro/features/workouts/data/routine_seed.dart';
import 'package:vyro/features/workouts/data/custom_routines_provider.dart';
import 'package:vyro/shared/models/user_profile.dart';
import 'package:vyro/shared/models/workout.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('LocalStore conserva listas y objetos JSON', () async {
    final preferences = await SharedPreferences.getInstance();
    final store = LocalStore(preferences);

    await store.saveJson(
      LocalStore.kProfile,
      const UserProfile(name: 'Ana').toMap(),
    );
    await store.saveJsonList(LocalStore.kWorkoutSessions, [
      {'id': 'session-1', 'durationSeconds': 90},
    ]);

    expect(store.readJson(LocalStore.kProfile)?['name'], 'Ana');
    expect(
      store.readJsonList(LocalStore.kWorkoutSessions).single['id'],
      'session-1',
    );
  });

  test('el catálogo de ejercicios tiene identificadores únicos y técnica', () {
    expect(kExerciseSeed.length, greaterThanOrEqualTo(60));
    expect(
      kExerciseSeed.map((exercise) => exercise.id).toSet(),
      hasLength(kExerciseSeed.length),
    );
    for (final exercise in kExerciseSeed) {
      expect(exercise.name.trim(), isNotEmpty);
      expect(exercise.instructions, isNotEmpty, reason: exercise.id);
      expect(exercise.breathing.trim(), isNotEmpty, reason: exercise.id);
    }
  });

  test('todas las rutinas recomendadas referencian ejercicios existentes', () {
    final exerciseIds = kExerciseSeed.map((exercise) => exercise.id).toSet();
    for (final routine in kRoutineSeed) {
      expect(routine.exercises, isNotEmpty, reason: routine.id);
      for (final item in routine.exercises) {
        expect(exerciseIds, contains(item.exerciseId), reason: routine.id);
        expect(item.sets, greaterThan(0), reason: routine.id);
        expect(item.restSeconds, greaterThanOrEqualTo(0), reason: routine.id);
      }
    }
  });

  test(
    'rutinas personalizadas se actualizan y eliminan sin duplicarse',
    () async {
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      );
      addTearDown(container.dispose);
      final notifier = container.read(customRoutinesProvider.notifier);
      final original = WorkoutRoutine(
        id: 'custom_test',
        name: 'Rutina inicial',
        description: '',
        goal: 'General',
        level: 'Principiante',
        durationMinutes: 20,
        equipment: const [],
        muscleGroups: const [],
        exercises: const [
          RoutineExercise(
            exerciseId: 'squat',
            sets: 3,
            reps: 10,
            restSeconds: 60,
          ),
        ],
        isCustom: true,
      );
      await notifier.save(original);
      await notifier.save(
        WorkoutRoutine(
          id: original.id,
          name: 'Rutina editada',
          description: original.description,
          goal: original.goal,
          level: original.level,
          durationMinutes: original.durationMinutes,
          equipment: original.equipment,
          muscleGroups: original.muscleGroups,
          exercises: original.exercises,
          isCustom: true,
        ),
      );
      expect(container.read(customRoutinesProvider), hasLength(1));
      expect(
        container.read(customRoutinesProvider).single.name,
        'Rutina editada',
      );

      await notifier.delete(original.id);
      expect(container.read(customRoutinesProvider), isEmpty);
    },
  );

  test('LocalStore se recupera si el JSON guardado está dañado', () async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(LocalStore.kProfile, '{invalid');
    await preferences.setString(LocalStore.kWorkoutSessions, '[invalid');
    final store = LocalStore(preferences);

    expect(store.readJson(LocalStore.kProfile), isNull);
    expect(store.readJsonList(LocalStore.kWorkoutSessions), isEmpty);
  });

  test('borrar datos personales conserva ajustes de apariencia', () async {
    final preferences = await SharedPreferences.getInstance();
    final store = LocalStore(preferences);
    await store.saveJson(
      LocalStore.kProfile,
      const UserProfile(name: 'Ana').toMap(),
    );
    await store.saveInt(LocalStore.kXP, 120);
    await preferences.setString('theme_mode', 'dark');

    await store.clearPersonalData();

    expect(store.readJson(LocalStore.kProfile), isNull);
    expect(preferences.containsKey(LocalStore.kXP), isFalse);
    expect(preferences.getString('theme_mode'), 'dark');
  });

  test(
    'el repositorio local persiste el perfil sin requerir Supabase',
    () async {
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      );
      addTearDown(container.dispose);
      final repository = container.read(profileRepositoryProvider);
      const profile = UserProfile(name: 'Ana', heightCm: 165, weightKg: 60);

      await repository.saveProfile(profile);
      final loaded = await repository.getProfile();

      expect(loaded.name, 'Ana');
      expect(loaded.bmi, closeTo(22.04, 0.02));
    },
  );

  test('el historial notifica y persiste una sesión', () async {
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);
    final started = DateTime(2026, 1, 1, 10);
    final session = WorkoutSession(
      id: 'session-1',
      routineName: 'Fuerza',
      startedAt: started,
      finishedAt: started.add(const Duration(minutes: 30)),
      durationSeconds: 1800,
      exercises: const [],
    );

    await container.read(workoutHistoryProvider.notifier).addSession(session);

    expect(container.read(workoutHistoryProvider).single.id, 'session-1');
    await container.read(workoutHistoryProvider.notifier).addSession(session);
    expect(container.read(workoutHistoryProvider), hasLength(1));
    final persisted = LocalStore(
      preferences,
    ).readJsonList(LocalStore.kWorkoutSessions);
    expect(persisted.single['routineName'], 'Fuerza');
  });
}
