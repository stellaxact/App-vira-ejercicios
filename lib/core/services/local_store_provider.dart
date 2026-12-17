import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/theme_controller.dart';
import 'local_store.dart';

final localStoreProvider = Provider<LocalStore>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return LocalStore(prefs);
});
