import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'screens/login.dart';
import 'screens/main_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/biometric_screen.dart';
import 'bloc/auth/auth_bloc.dart';
import 'bloc/auth/auth_state.dart';

class AppRunner extends StatefulWidget {
  const AppRunner({super.key});

  @override
  State<AppRunner> createState() => _AppRunnerState();
}

class _AppRunnerState extends State<AppRunner> {
  bool _showSplash = true;

  void _onSplashComplete() {
    setState(() {
      _showSplash = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        // If we become unauthenticated (e.g., due to 401), ensure we're not showing splash
        // This handles the case where a 401 error triggers logout during app usage
        if (state is AuthUnauthenticated && !_showSplash) {
          // Already handled by BlocBuilder below, but we can add additional logic here if needed
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          print('DEBUG: AppRunner - Current state: ${state.runtimeType}');
          
          // Show splash screen first, but listen to auth state in the background
          if (_showSplash) {
            // While splash is showing, we still listen to auth state
            // This ensures smooth transition when splash completes
            return SplashScreen(onAnimationComplete: _onSplashComplete);
          }

          // After splash, show normal app flow based on auth state
          if (state is AuthLoading) {
            print('DEBUG: AppRunner - Showing loading screen');
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

          // If user needs biometric authentication (on app start with valid token)
          if (state is AuthNeedsBiometric) {
            print('DEBUG: AppRunner - Showing biometric screen for app start');
            return const BiometricScreen();
          }

          // If biometric is verified, show main screen
          if (state is AuthBiometricVerified) {
            return const MainScreen();
          }

          // Legacy: If authenticated (shouldn't happen with new flow, but keep for safety)
          if (state is AuthAuthenticated) {
            return const MainScreen();
          }

          // AuthUnauthenticated or AuthInitial or AuthError
          // Always show login screen - no direct access
          return const LoginScreen();
        },
      ),
    );
  }
}


