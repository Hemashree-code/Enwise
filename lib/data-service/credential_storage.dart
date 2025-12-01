import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CredentialStorage {
  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  static const String _usernameKey = 'biometric_username';
  static const String _passwordKey = 'biometric_password';

  /// Store credentials securely
  static Future<void> storeCredentials(String username, String password) async {
    try {
      await _storage.write(key: _usernameKey, value: username);
      await _storage.write(key: _passwordKey, value: password);
      print('DEBUG: CredentialStorage - Credentials stored successfully');
    } catch (e) {
      print('DEBUG: CredentialStorage - Error storing credentials: $e');
      rethrow;
    }
  }

  /// Get stored username
  static Future<String?> getUsername() async {
    try {
      return await _storage.read(key: _usernameKey);
    } catch (e) {
      print('DEBUG: CredentialStorage - Error reading username: $e');
      return null;
    }
  }

  /// Get stored password
  static Future<String?> getPassword() async {
    try {
      return await _storage.read(key: _passwordKey);
    } catch (e) {
      print('DEBUG: CredentialStorage - Error reading password: $e');
      return null;
    }
  }

  /// Get stored credentials
  static Future<Map<String, String?>> getCredentials() async {
    try {
      final username = await getUsername();
      final password = await getPassword();
      return {
        'username': username,
        'password': password,
      };
    } catch (e) {
      print('DEBUG: CredentialStorage - Error reading credentials: $e');
      return {'username': null, 'password': null};
    }
  }

  /// Check if credentials are stored
  static Future<bool> hasStoredCredentials() async {
    try {
      final username = await getUsername();
      final password = await getPassword();
      return username != null && password != null && username.isNotEmpty && password.isNotEmpty;
    } catch (e) {
      print('DEBUG: CredentialStorage - Error checking credentials: $e');
      return false;
    }
  }

  /// Delete stored credentials
  static Future<void> deleteCredentials() async {
    try {
      await _storage.delete(key: _usernameKey);
      await _storage.delete(key: _passwordKey);
      print('DEBUG: CredentialStorage - Credentials deleted successfully');
    } catch (e) {
      print('DEBUG: CredentialStorage - Error deleting credentials: $e');
      rethrow;
    }
  }
}

