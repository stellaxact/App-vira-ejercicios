import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vyro/core/theme/theme_controller.dart';
import 'package:vyro/features/workouts/data/routine_seed.dart';
import 'package:vyro/features/workouts/presentation/active_workout_screen.dart';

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

    final completeButton = find.text('Completar serie');
    await tester.scrollUntilVisible(
      completeButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(completeButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.textContaining('Serie 2 de'), findsOneWidget);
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

    await tester.tap(find.text('Pausar entrenamiento'));
    await tester.pump();
    expect(
      find.text('Entrenamiento en pausa. El cronómetro está detenido.'),
      findsOneWidget,
    );
    expect(find.text('Reanudar entrenamiento'), findsOneWidget);

    await tester.tap(find.text('Reanudar entrenamiento'));
    await tester.pump();
    expect(find.text('Pausar entrenamiento'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
