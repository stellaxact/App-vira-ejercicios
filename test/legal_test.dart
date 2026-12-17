import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vyro/core/theme/theme_controller.dart';
import 'package:vyro/features/auth/presentation/register_screen.dart';

void main() {
  testWidgets('el registro permite consultar la información de privacidad', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    dotenv.testLoad(
      fileInput:
          'SUPABASE_URL=https://YOUR_PROJECT.supabase.co\nSUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY',
    );
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const MaterialApp(home: RegisterScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Leer privacidad'));
    await tester.tap(find.text('Leer privacidad'));
    await tester.pumpAndSettle();

    expect(find.text('Política de privacidad'), findsOneWidget);
    expect(find.textContaining('Supabase Auth procesa'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
