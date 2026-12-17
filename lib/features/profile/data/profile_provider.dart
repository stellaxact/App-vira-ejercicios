import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/local_store.dart';
import '../../../core/services/local_store_provider.dart';
import '../../../shared/models/user_profile.dart';

final userProfileProvider =
    StateNotifierProvider<UserProfileNotifier, UserProfile>((ref) {
      final store = ref.watch(localStoreProvider);
      return UserProfileNotifier(store);
    });

class UserProfileNotifier extends StateNotifier<UserProfile> {
  UserProfileNotifier(this._store)
    : super(() {
        final map = _store.readJson(LocalStore.kProfile);
        return map == null ? const UserProfile() : UserProfile.fromMap(map);
      }());
  final LocalStore _store;

  Future<void> save(UserProfile profile) async {
    state = profile;
    await _store.saveJson(LocalStore.kProfile, profile.toMap());
  }
}
