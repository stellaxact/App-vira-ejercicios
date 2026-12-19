import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vyro/app.dart';
import 'package:vyro/core/theme/theme_controller.dart';

/// Recorre el Inicio completo con tamaños de celular y falla si algo se desborda.
void main() {
  const phones = {
    'Android pequeño 360x640': Size(360, 640),
    'iPhone 14 390x844': Size(390, 844),
    'Pixel 7 412x915': Size(412, 915),
  };

  for (final phone in phones.entries) {
    testWidgets('Inicio sin desbordes en ${phone.key}', (tester) async {
      tester.view.physicalSize = phone.value;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({'onboarding_seen': true});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const VyroApp(),
        ),
      );
      await tester.pumpAndSettle();

      for (var i = 0; i < 25; i++) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
        await tester.pump();
      }
      for (final tab in ['Entrenar', 'Nutrición', 'Perfil']) {
        await tester.tap(find.text(tab).last);
        await tester.pump(const Duration(milliseconds: 600));
        final earlyError = tester.takeException();
        expect(earlyError, isNull, reason: 'Error al abrir $tab: $earlyError');
        for (var i = 0; i < 12; i++) {
          final s = find.byType(Scrollable);
          if (s.evaluate().isEmpty) break;
          await tester.drag(s.first, const Offset(0, -300));
          await tester.pump();
        }
        final tabError = tester.takeException();
        expect(tabError, isNull, reason: 'Error al desplazar $tab: $tabError');
      }
      expect(tester.takeException(), isNull);
    });
  }
}
