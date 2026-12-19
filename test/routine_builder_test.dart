import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vyro/core/theme/theme_controller.dart';
import 'package:vyro/features/workouts/presentation/routine_builder_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('crear rutina guÃ­a nombre, ejercicio y guardado', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const MaterialApp(home: RoutineBuilderScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final save = find.text('Guardar mi rutina');
    expect(save, findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.ancestor(of: save, matching: find.byType(FilledButton)),
          )
          .onPressed,
      isNull,
    );

    await tester.enterText(find.byType(TextField).first, 'Rutina de prueba');
    await tester.pump();
    expect(
      tester
          .widget<FilledButton>(
            find.ancestor(of: save, matching: find.byType(FilledButton)),
          )
          .onPressed,
      isNull,
    );

    tester.testTextInput.hide();
    await tester.ensureVisible(find.text('Elegir ejercicios'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Elegir ejercicios'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Flexiones').first,
      -180,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Flexiones').first);
    await tester.pumpAndSettle();

    expect(find.textContaining('Flexiones'), findsWidgets);
    expect(
      tester
          .widget<FilledButton>(
            find.ancestor(of: save, matching: find.byType(FilledButton)),
          )
          .onPressed,
      isNotNull,
    );
    expect(tester.takeException(), isNull);
  });
}
