import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vyro/core/theme/theme_controller.dart';
import 'package:vyro/features/workouts/data/routine_seed.dart';
import 'package:vyro/features/workouts/presentation/active_workout_screen.dart';
import 'package:vyro/shared/models/workout.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('completar una serie avanza al siguiente registro', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final routine = kRoutineSeed.first;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: MaterialApp(home: ActiveWorkoutScreen(routine: routine)),
      ),
    );
    await tester.pump();
    await _startWorkout(tester);
    await tester.pump();

    final completeButton = find.text('LISTO');
    await tester.tap(completeButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Descanso'), findsOneWidget);
    await tester.tap(find.text('Saltar descanso'));
    await tester.pump();
    expect(find.textContaining('Serie 2 de'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('durante la sesión se ven la imagen y las instrucciones', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: MaterialApp(home: ActiveWorkoutScreen(routine: kRoutineSeed.first)),
      ),
    );
    await tester.pump();
    await _startWorkout(tester);
    await tester.pump();

    expect(find.byType(Image), findsWidgets);
    expect(find.textContaining('Haz '), findsWidgets);
    expect(find.text('CÓMO HACERLO'), findsOneWidget);
    expect(find.textContaining('Respiración:'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pausar y reanudar detiene el estado de la sesión', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: MaterialApp(
          home: ActiveWorkoutScreen(routine: kRoutineSeed.first),
        ),
      ),
    );
    await tester.pump();
    await _startWorkout(tester);
    await tester.pump();

    await tester.tap(find.byTooltip('Pausar entrenamiento'));
    await tester.pump();
    expect(find.textContaining('Entrenamiento en pausa'), findsWidgets);
    expect(find.byTooltip('Reanudar entrenamiento'), findsOneWidget);

    await tester.tap(find.byTooltip('Reanudar entrenamiento'));
    await tester.pump();
    expect(find.byTooltip('Pausar entrenamiento'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('una serie por tiempo termina y abre el descanso', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    const routine = WorkoutRoutine(
      id: 'timed_test',
      name: 'Tiempo',
      description: '',
      goal: 'General',
      level: 'Principiante',
      durationMinutes: 5,
      equipment: [],
      muscleGroups: [],
      exercises: [
        RoutineExercise(
          exerciseId: 'plank',
          sets: 2,
          reps: 0,
          durationSeconds: 2,
          restSeconds: 5,
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const MaterialApp(home: ActiveWorkoutScreen(routine: routine)),
      ),
    );
    await tester.pump();
    await _startWorkout(tester);
    await tester.pump();
    await tester.tap(find.text('Iniciar serie cronometrada'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Descanso'), findsOneWidget);
    await tester.tap(find.text('Saltar descanso'));
    await tester.pump();
    expect(find.textContaining('Serie 2 de'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _startWorkout(WidgetTester tester) async {
  final startButton = find.text('COMENZAR RUTINA');
  await tester.ensureVisible(startButton);
  await tester.tap(startButton);
  await tester.pump();
}
