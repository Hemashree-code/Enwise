import 'package:jwt_decoder/jwt_decoder.dart';
import '../../models/auth/user_data.dart';
import '../api_service.dart';
import '../local_storage.dart';

class AuthService {

  // Login and store user data
  static Future<UserData> login(String username, String password) async {
    try {
      print('DEBUG: AuthService.login called for user: $username');
      // 1. Call login API
      print('DEBUG: Calling ApiService.login...');
      final loginResponse = await ApiService.login(username, password);
      print('DEBUG: Login API response received: ${loginResponse.keys}');
      
      // 2. Extract access_token from login response
      final String accessToken = loginResponse['access_token'] ?? '';
      
      if (accessToken.isEmpty) {
        throw Exception('No access_token found in login response');
      }

      // 3. Decode JWT to get payload
      Map<String, dynamic> decodedToken = JwtDecoder.decode(accessToken);
      
      // 4. Extract role from JWT payload (it's 'role' singular, not 'roles')
      List<String> roles = [];
      if (decodedToken['role'] != null) {
        roles = [decodedToken['role'].toString()];
      }

      // 5. Use access token to get site summary
      final siteSummary = await ApiService.getSiteSummary(accessToken);
      
      // 6. Extract site ID from data.site_id (nested in 'data' object)
      final data = siteSummary['data'];
      int? siteId;
      String userRole = '';
      String userName = '';
      
      if (data != null && data is Map<String, dynamic>) {
        // Extract site_id as integer
        if (data['site_id'] != null) {
          if (data['site_id'] is int) {
            siteId = data['site_id'] as int;
          } else if (data['site_id'] is String) {
            siteId = int.tryParse(data['site_id'] as String);
          } else {
            siteId = int.tryParse(data['site_id'].toString());
          }
        }
        userRole = data['userRole']?.toString() ?? '';
        userName = data['user_name']?.toString() ?? '';
        
        // Use userRole from site summary if available, otherwise use from JWT
        if (userRole.isNotEmpty && roles.isEmpty) {
          roles = [userRole];
        }
      }
      
      if (siteId == null || siteId == 0) {
        throw Exception('Site ID not found in site summary');
      }

      // 7. Store data in LocalStorage
      final finalUserRole = userRole.isNotEmpty ? userRole : (roles.isNotEmpty ? roles.first : '');
      final finalUserName = userName.isNotEmpty ? userName : (decodedToken['username']?.toString() ?? username);
      
      LocalStorage.put(StorageKey.accessToken, accessToken);
      LocalStorage.put(StorageKey.refreshToken, loginResponse['refresh_token'] ?? '');
      LocalStorage.put(StorageKey.siteId, siteId); // Store as integer
      LocalStorage.put(StorageKey.userRole, finalUserRole);
      LocalStorage.put(StorageKey.userName, finalUserName);
      LocalStorage.put(StorageKey.userId, decodedToken['user_id']?.toString());

      // 8. Create UserData object for return
      final userData = UserData(
        accessToken: accessToken,
        roles: finalUserRole.isNotEmpty ? [finalUserRole] : roles,
        siteId: siteId, // Already an int
        userId: decodedToken['user_id']?.toString(),
        username: finalUserName,
      );

      return userData;
    } catch (e) {
      throw Exception('Authentication failed: $e');
    }
  }

  // Get stored user data
  static UserData? getStoredUserData() {
    final accessToken = LocalStorage.get(StorageKey.accessToken);
    if (accessToken == null) {
      return null;
    }

    // Get siteId as integer
    int siteId = 0;
    final siteIdValue = LocalStorage.get(StorageKey.siteId);
    if (siteIdValue != null) {
      if (siteIdValue is int) {
        siteId = siteIdValue;
      } else if (siteIdValue is String) {
        siteId = int.tryParse(siteIdValue) ?? 0;
      } else {
        siteId = int.tryParse(siteIdValue.toString()) ?? 0;
      }
    }

    final userRole = LocalStorage.get(StorageKey.userRole)?.toString() ?? '';
    final userName = LocalStorage.get(StorageKey.userName)?.toString() ?? '';
    final userId = LocalStorage.get(StorageKey.userId)?.toString();

    if (siteId == 0) {
      return null; // Invalid siteId
    }

    return UserData(
      accessToken: accessToken.toString(),
      roles: userRole.isNotEmpty ? [userRole] : [],
      siteId: siteId,
      userId: userId,
      username: userName,
    );
  }

  // Check if user is logged in
  static bool isLoggedIn() {
    return getStoredUserData() != null;
  }

  // Check if user has a specific role
  static bool hasRole(String role) {
    final userData = getStoredUserData();
    if (userData == null) return false;
    return userData.roles.contains(role);
  }

  // Check if user has any of the specified roles
  static bool hasAnyRole(List<String> roles) {
    final userData = getStoredUserData();
    if (userData == null) return false;
    return roles.any((role) => userData.roles.contains(role));
  }

  // Logout
  static Future<void> logout() async {
    LocalStorage.delete(StorageKey.accessToken);
    LocalStorage.delete(StorageKey.refreshToken);
    LocalStorage.delete(StorageKey.siteId);
    LocalStorage.delete(StorageKey.userRole);
    LocalStorage.delete(StorageKey.userName);
    LocalStorage.delete(StorageKey.userId);
  }

  // Get access token for API calls
  static String? getAccessToken() {
    return getStoredUserData()?.accessToken;
  }

  // Get refresh token (if stored)
  static String? getRefreshToken() {
    return LocalStorage.get(StorageKey.refreshToken)?.toString();
  }

  // Get site ID as integer
  static int? getSiteId() {
    final siteIdValue = LocalStorage.get(StorageKey.siteId);
    if (siteIdValue == null) return null;
    
    if (siteIdValue is int) {
      return siteIdValue;
    } else if (siteIdValue is String) {
      return int.tryParse(siteIdValue);
    } else {
      return int.tryParse(siteIdValue.toString());
    }
  }

  // Get user role
  static String? getUserRole() {
    return LocalStorage.get(StorageKey.userRole)?.toString();
  }

  // Get user name
  static String? getUserName() {
    return LocalStorage.get(StorageKey.userName)?.toString();
  }
}

