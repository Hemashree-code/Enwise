import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data-service/auth/auth_service.dart';
import '../../data-service/credential_storage.dart';
import '../../data-service/biometric_preference.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(const AuthInitial()) {
    on<AuthCheckStatus>(_onAuthCheckStatus);
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
    on<AuthBiometricRequested>(_onAuthBiometricRequested);
    on<AuthBiometricVerificationSuccess>(_onAuthBiometricVerificationSuccess);
    on<AuthBiometricFailed>(_onAuthBiometricFailed);
    on<AuthBiometricLoginRequested>(_onAuthBiometricLoginRequested);
    on<AuthBiometricEnabled>(_onAuthBiometricEnabled);
    on<AuthRequestLogout>(_onAuthRequestLogout);
  }

  Future<void> _onAuthCheckStatus(
    AuthCheckStatus event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final userData = AuthService.getStoredUserData();
      if (userData != null) {
        // User has valid token
        // Always require authentication - either biometric or login
        // Never allow direct access to app
        if (BiometricPreference.isBiometricEnabled()) {
          // If biometric is enabled, require biometric verification
          emit(AuthNeedsBiometric(userData));
        } else {
          // If biometric is not enabled, require login
          // Don't clear token, but require login screen
          // This ensures user always authenticates
          emit(const AuthUnauthenticated());
        }
      } else {
        // No token, require login
        emit(const AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onAuthLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    print('DEBUG: AuthBloc received AuthLoginRequested event');
    emit(const AuthLoading());
    try {
      print('DEBUG: Calling AuthService.login...');
      final userData = await AuthService.login(
        event.username,
        event.password,
      );
      print('DEBUG: Login successful, user data received');
      
      // After successful login with username/password:
      // - If user explicitly logged in (skipBiometric = false), go directly to dashboard
      // - Only require biometric on app startup (when checking stored token)
      // - If biometric is not enabled, show enable dialog
      if (event.skipBiometric || !BiometricPreference.isBiometricEnabled()) {
        print('DEBUG: AuthBloc - Going directly to dashboard (skipBiometric=${event.skipBiometric}, biometricEnabled=${BiometricPreference.isBiometricEnabled()})');
        print('DEBUG: AuthBloc - Storing credentials for biometric dialog: username=${event.username}, password=${event.password.isNotEmpty ? "***" : ""}');
        // Store credentials for biometric enable dialog
        emit(AuthBiometricVerified(userData, username: event.username, password: event.password));
        print('DEBUG: AuthBloc - AuthBiometricVerified emitted with credentials');
      } else {
        // This should not happen for manual login, but keep for safety
        print('DEBUG: AuthBloc - Biometric enabled, but user logged in manually - going to dashboard anyway');
        emit(AuthBiometricVerified(userData, username: event.username, password: event.password));
      }
    } catch (e) {
      print('DEBUG: Login error: $e');
      emit(AuthError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onAuthLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await AuthService.logout();
      emit(const AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onAuthBiometricRequested(
    AuthBiometricRequested event,
    Emitter<AuthState> emit,
  ) async {
    // This event is handled by the biometric screen
    // The screen will call authenticate and then dispatch AuthBiometricVerified or AuthBiometricFailed
  }

  Future<void> _onAuthBiometricVerificationSuccess(
    AuthBiometricVerificationSuccess event,
    Emitter<AuthState> emit,
  ) async {
    // Biometric verified, user can proceed to dashboard
    emit(AuthBiometricVerified(event.userData));
  }

  Future<void> _onAuthBiometricFailed(
    AuthBiometricFailed event,
    Emitter<AuthState> emit,
  ) async {
    // Biometric failed, stay in needs biometric state
    // Get current user data to maintain the state
    final userData = AuthService.getStoredUserData();
    if (userData != null) {
      emit(AuthNeedsBiometric(userData));
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onAuthBiometricLoginRequested(
    AuthBiometricLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    print('DEBUG: AuthBloc - Biometric login requested');
    emit(const AuthLoading());
    try {
      // Get stored credentials
      final credentials = await CredentialStorage.getCredentials();
      final username = credentials['username'];
      final password = credentials['password'];

      if (username == null || password == null || username.isEmpty || password.isEmpty) {
        print('DEBUG: AuthBloc - No stored credentials found');
        emit(const AuthError('No stored credentials found. Please login with username and password.'));
        return;
      }

      print('DEBUG: AuthBloc - Using stored credentials to login');
      // Login using stored credentials
      final userData = await AuthService.login(username, password);
      print('DEBUG: AuthBloc - Biometric login successful');
      
      // Go directly to dashboard after biometric login (no need to show enable dialog)
      emit(AuthBiometricVerified(userData));
    } catch (e) {
      print('DEBUG: AuthBloc - Biometric login error: $e');
      emit(AuthError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onAuthBiometricEnabled(
    AuthBiometricEnabled event,
    Emitter<AuthState> emit,
  ) async {
    try {
      print('DEBUG: AuthBloc - Enabling biometric login');
      // Store credentials securely
      await CredentialStorage.storeCredentials(event.username, event.password);
      // Enable biometric preference
      await BiometricPreference.enableBiometric();
      print('DEBUG: AuthBloc - Biometric enabled successfully');
      // Current state remains unchanged
    } catch (e) {
      print('DEBUG: AuthBloc - Error enabling biometric: $e');
      emit(AuthError('Failed to enable biometric: $e'));
    }
  }

  Future<void> _onAuthRequestLogout(
    AuthRequestLogout event,
    Emitter<AuthState> emit,
  ) async {
    try {
      print('DEBUG: AuthBloc - User requesting logout, clearing session');
      // Clear stored token to force login
      await AuthService.logout();
      emit(const AuthUnauthenticated());
    } catch (e) {
      print('DEBUG: AuthBloc - Error during logout: $e');
      emit(const AuthUnauthenticated());
    }
  }
}

