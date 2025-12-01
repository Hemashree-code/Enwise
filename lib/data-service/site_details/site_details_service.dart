import '../../models/site-details/side_details_model.dart';
import '../api_service.dart';
import '../auth/auth_service.dart';
import '../exceptions/unauthorized_exception.dart';

class SiteDetailsService {
  static Future<SiteDetailsModel> getSiteDetails() async {
    try {
      print('DEBUG: SiteDetailsService - getSiteDetails called');
      final accessToken = AuthService.getAccessToken();
      if (accessToken == null) {
        throw Exception('User not authenticated. Please login again.');
      }
      final siteId = AuthService.getSiteId();
      if (siteId == null) {
        throw Exception('Site ID not found. Please login again.');
      }

      final response = await ApiService.getSiteDashboardDetails(accessToken, siteId);
      
      // Extract siteDetails from response
      if (response['siteDetails'] != null) {
        return SiteDetailsModel.fromJson(response['siteDetails'] as Map<String, dynamic>);
      } else {
        throw Exception('No siteDetails found in API response');
      }
    } on UnauthorizedException {
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: SiteDetailsService - ERROR: $e');
      print('DEBUG: SiteDetailsService - Stack trace: $stackTrace');
      throw Exception('Failed to get site details: $e');
    }
  }
}

