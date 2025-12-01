import 'package:equatable/equatable.dart';

import '../../models/auth/user_data.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthLoginRequested extends AuthEvent {
  final String username;
  final String password;
  final bool skipBiometric; // If true, skip biometric even if enabled

  const AuthLoginRequested({
    required this.username,
    required this.password,
    this.skipBiometric = false,
  });

  @override
  List<Object?> get props => [username, password, skipBiometric];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthCheckStatus extends AuthEvent {
  const AuthCheckStatus();
}

class AuthBiometricRequested extends AuthEvent {
  const AuthBiometricRequested();
}

class AuthBiometricVerificationSuccess extends AuthEvent {
  final UserData userData;

  const AuthBiometricVerificationSuccess(this.userData);

  @override
  List<Object?> get props => [userData];
}

class AuthBiometricFailed extends AuthEvent {
  const AuthBiometricFailed();
}

class AuthBiometricLoginRequested extends AuthEvent {
  const AuthBiometricLoginRequested();
}

class AuthBiometricEnabled extends AuthEvent {
  final String username;
  final String password;

  const AuthBiometricEnabled({
    required this.username,
    required this.password,
  });

  @override
  List<Object?> get props => [username, password];
}

class AuthRequestLogout extends AuthEvent {
  const AuthRequestLogout();
}


