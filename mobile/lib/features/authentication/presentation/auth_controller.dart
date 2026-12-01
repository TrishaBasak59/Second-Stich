import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../../shared/models/user_model.dart';
import '../data/auth_repository.dart';

class AuthState {
  const AuthState({
    this.user,
    this.isInitialized = false,
    this.hasSeenOnboarding = false,
    this.isBusy = false,
    this.errorMessage,
  });

  final UserModel? user;
  final bool isInitialized;
  final bool hasSeenOnboarding;
  final bool isBusy;
  final String? errorMessage;

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    UserModel? user,
    bool clearUser = false,
    bool? isInitialized,
    bool? hasSeenOnboarding,
    bool? isBusy,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isInitialized: isInitialized ?? this.isInitialized,
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
      isBusy: isBusy ?? this.isBusy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(
    ref.watch(authRepositoryProvider),
    ref.watch(secureStorageProvider),
  );
});

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repo, this._storage) : super(const AuthState());

  final AuthRepository _repo;
  final SecureStorageService _storage;

  Future<void> initialize() async {
    if (state.isInitialized) return;
    final seenOnboarding = await _storage.hasSeenOnboarding();
    final user = await _repo.restoreSession();
    state = state.copyWith(
      user: user,
      hasSeenOnboarding: seenOnboarding,
      isInitialized: true,
    );
  }

  Future<void> completeOnboarding() async {
    await _storage.setOnboardingSeen();
    state = state.copyWith(hasSeenOnboarding: true);
  }

  Future<bool> login({required String email, required String password}) async {
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final user = await _repo.login(email: email, password: password);
      await _storage.setOnboardingSeen();
      state = state.copyWith(
        user: user,
        hasSeenOnboarding: true,
        isBusy: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isBusy: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final user = await _repo.register(
        fullName: fullName,
        email: email,
        password: password,
        phone: phone,
      );
      await _storage.setOnboardingSeen();
      state = state.copyWith(
        user: user,
        hasSeenOnboarding: true,
        isBusy: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isBusy: false, errorMessage: e.toString());
      return false;
    }
  }

  void updateUser(UserModel user) {
    state = state.copyWith(user: user);
  }

  Future<void> logout() async {
    state = state.copyWith(isBusy: true);
    await _repo.logout();
    state = state.copyWith(clearUser: true, isBusy: false, clearError: true);
  }
}
