import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stardust/features/authentication/domain/entities/user_profile.dart';
import 'package:stardust/features/authentication/domain/repositories/auth_repository.dart';
import 'package:stardust/core/navigation/router.dart';
import 'package:stardust/core/providers/repository_providers.dart';

// Authentication UI loading/error state
class AuthState {
  final bool isLoading;
  final String? errorMessage;
  final UserProfile? profile;

  AuthState({this.isLoading = false, this.errorMessage, this.profile});

  AuthState copyWith({
    bool? isLoading,
    String? errorMessage,
    UserProfile? profile,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      profile: profile ?? this.profile,
    );
  }
}

class AuthController extends Notifier<AuthState> {
  late AuthRepository _authRepository;

  @override
  AuthState build() {
    _authRepository = ref.watch(authRepositoryProvider);
    final subscription = _authRepository.userProfileChanges.listen((profile) {
      state = state.copyWith(profile: profile);
      ref.read(authStateProvider.notifier).setAuthenticated(profile != null);
    });
    ref.onDispose(subscription.cancel);
    return AuthState();
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final profile = await _authRepository.logInWithEmail(
        email: email,
        password: password,
      );
      state = state.copyWith(isLoading: false, profile: profile);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> signUp(String email, String password, String displayName) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final profile = await _authRepository.signUpWithEmail(
        email: email,
        password: password,
        displayName: displayName,
      );
      state = state.copyWith(isLoading: false, profile: profile);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> loginWithGoogle() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final profile = await _authRepository.logInWithGoogle();
      state = state.copyWith(isLoading: false, profile: profile);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<void> logOut() async {
    await _authRepository.logOut();
    ref.read(authStateProvider.notifier).setAuthenticated(false);
    state = AuthState();
  }

  Future<void> resetPassword(String email) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _authRepository.sendForgotPasswordEmail(email);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      rethrow;
    }
  }

  Future<void> gainXp(int xpPoints) async {
    if (state.profile == null) return;
    final newXp = state.profile!.xp + xpPoints;

    // Astronomer level thresholds:
    // Stargazer: < 200 XP
    // Sky Watcher: 200 - 500 XP
    // Planet Hunter: 500 - 1000 XP
    // Deep Space Explorer: 1000 - 2000 XP
    // Cosmic Navigator: >= 2000 XP
    String level = 'Stargazer';
    if (newXp >= 2000) {
      level = 'Cosmic Navigator';
    } else if (newXp >= 1000) {
      level = 'Deep Space Explorer';
    } else if (newXp >= 500) {
      level = 'Planet Hunter';
    } else if (newXp >= 200) {
      level = 'Sky Watcher';
    }

    final updated = await _authRepository.updateProfile(
      xp: newXp,
      astronomerLevel: level,
    );
    state = state.copyWith(profile: updated);
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
