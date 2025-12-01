import '../../models/device/device_response_model.dart';
import '../api_service.dart';
import '../auth/auth_service.dart';
import '../exceptions/unauthorized_exception.dart';

class DeviceService {
  static Future<DevicesListResponseModel> getDevices() async {
    try {
      print('DEBUG: DeviceService - getDevices called');
      final accessToken = AuthService.getAccessToken();
      if (accessToken == null) {
        throw Exception('User not authenticated. Please login again.');
      }
      final siteId = AuthService.getSiteId();
      if (siteId == null) {
        throw Exception('Site ID not found. Please login again.');
      }

      final response = await ApiService.getDevices(accessToken, siteId);
      return DevicesListResponseModel.fromJson(response);
    } on UnauthorizedException {
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: DeviceService - getDevices Error: $e');
      print('DEBUG: DeviceService - Stack trace: $stackTrace');
      throw Exception('Failed to get devices: $e');
    }
  }
}




