import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vyro/app.dart';
import 'package:vyro/core/theme/theme_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('completar onboarding guarda el perfil y evita repetirlo', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const VyroApp(),
      ),
    );
    await tester.pumpAndSettle();

    for (var step = 0; step < 4; step++) {
      await tester.tap(find.text('Siguiente'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Finalizar'));
    await tester.pumpAndSettle();

    expect(preferences.getBool('onboarding_seen'), isTrue);
    expect(find.textContaining('Hola'), findsOneWidget);
  });
}
