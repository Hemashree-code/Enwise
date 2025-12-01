import 'package:equatable/equatable.dart';
import '../../models/auth/user_data.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final UserData userData;

  const AuthAuthenticated(this.userData);

  @override
  List<Object?> get props => [userData];
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

class AuthNeedsBiometric extends AuthState {
  final UserData userData;

  const AuthNeedsBiometric(this.userData);

  @override
  List<Object?> get props => [userData];
}

class AuthBiometricVerified extends AuthState {
  final UserData userData;
  final String? username; // Store username for biometric enable dialog
  final String? password; // Store password for biometric enable dialog

  const AuthBiometricVerified(this.userData, {this.username, this.password});

  @override
  List<Object?> get props => [userData, username, password];
}


