import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vyro/app.dart';
import 'package:vyro/core/theme/theme_controller.dart';

void main() {
  testWidgets('VyroApp renderiza la pantalla de inicio', (tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const VyroApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Hola'), findsOneWidget);
    expect(find.text('Entrenar'), findsOneWidget);
    expect(find.text('0/3 sesiones'), findsOneWidget);
  });

  testWidgets('Iniciar rutina abre directamente la sesión activa', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const VyroApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Iniciar rutina'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Iniciar rutina'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Sentadilla'), findsOneWidget);
  });
}
