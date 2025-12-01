/// Exception thrown when API returns 401 Unauthorized
/// This indicates invalid credentials or expired token
class UnauthorizedException implements Exception {
  final String message;

  UnauthorizedException([this.message = 'Unauthorized - Invalid credentials']);

  @override
  String toString() => message;
}

