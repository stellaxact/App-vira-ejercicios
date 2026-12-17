import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/local_store_provider.dart';
import '../../services/local_store.dart';
import '../../../shared/models/user_profile.dart';

/// Repositorio local de perfiles; los datos físicos permanecen en el dispositivo.
class ProfileRepository {
  ProfileRepository(this._store);
  final LocalStore _store;

  /// Obtiene el perfil del usuario autenticado.
  Future<UserProfile> getProfile() async {
    final data = _store.readJson(LocalStore.kProfile);
    return data == null ? const UserProfile() : UserProfile.fromMap(data);
  }

  /// Guarda o actualiza el perfil.
  Future<void> saveProfile(UserProfile profile) async {
    await _store.saveJson(LocalStore.kProfile, profile.toMap());
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(localStoreProvider));
});
