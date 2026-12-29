import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/features/backup/domain/auth_repository.dart';
import 'package:glufri/features/backup/domain/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _userCacheKey = 'lastKnownUser';

/// Flag che distingue un login interattivo avviato dall'utente
/// dall'idratazione iniziale dello stato di autenticazione all'avvio dell'app.
final interactiveLoginPendingProvider = StateProvider<bool>((ref) => false);

class UserNotifier extends StateNotifier<UserModel?> {
  final Ref _ref;
  UserNotifier(this._ref) : super(_initialUser(_ref)) {
    _loadUserFromCache();
    _listenToAuthChanges();
  }

  static UserModel? _initialUser(Ref ref) {
    try {
      final current = ref.read(authRepositoryProvider).currentUser;
      if (current != null) {
        return UserModel(
          uid: current.uid,
          email: current.email,
          displayName: current.displayName,
          photoURL: current.photoURL,
        );
      }
    } catch (_) {
      // In ambienti di test senza Firebase inizializzato, parte da null.
    }
    return null;
  }

  void _listenToAuthChanges() {
    _ref.listen(authStateChangesProvider, (previous, authState) async {
      final user = authState.value;
      if (user != null) {
        final userModel = UserModel(
          uid: user.uid,
          email: user.email,
          displayName: user.displayName,
          photoURL: user.photoURL,
        );
        state = userModel;
        await _saveUserToCache(userModel);
      } else if (authState.hasValue) {
        state = null;
        await _clearUserCache();
      }
    });
  }

  Future<void> _loadUserFromCache() async {
    if (state != null) return;
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_userCacheKey);
    if (jsonString != null && state == null) {
      state = UserModel.fromJson(json.decode(jsonString));
    }
  }

  Future<void> _saveUserToCache(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userCacheKey, json.encode(user.toJson()));
  }

  Future<void> _clearUserCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userCacheKey);
  }

  Future<void> signOut() async {
    await _ref.read(authRepositoryProvider).signOut();
  }
}

final userProvider = StateNotifierProvider<UserNotifier, UserModel?>((ref) {
  return UserNotifier(ref);
});
