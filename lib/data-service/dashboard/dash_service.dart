import '../../models/dashboard/real_site_details.dart';
import '../../models/dashboard/latest_station_parameters.dart';
import '../../models/dashboard/stddev_response.dart';
import '../../models/dashboard/stddev_7days_response.dart';
import '../api_service.dart';
import '../auth/auth_service.dart';
import '../exceptions/unauthorized_exception.dart';

class DashService {
  // Get real-time dashboard details
  static Future<DashRealTimeDetailsModel> getRealTimeDetails() async {
    try {
      print('DEBUG: DashService - getRealTimeDetails called');
      
      // 1. Get access token and site ID from AuthService
      print('DEBUG: DashService - Getting access token from AuthService');
      final accessToken = AuthService.getAccessToken();
      if (accessToken == null) {
        print('DEBUG: DashService - ERROR: Access token is null');
        throw Exception('User not authenticated. Please login again.');
      }
      print('DEBUG: DashService - Access token retrieved: ${accessToken.substring(0, 20)}...');

      print('DEBUG: DashService - Getting site ID from AuthService');
      final siteId = AuthService.getSiteId();
      if (siteId == null) {
        print('DEBUG: DashService - ERROR: Site ID is null');
        throw Exception('Site ID not found. Please login again.');
      }
      print('DEBUG: DashService - Site ID retrieved: $siteId (type: ${siteId.runtimeType})');

      // 2. Call API to get real-time details
      print('DEBUG: DashService - Calling ApiService.getRealTimeDetails with siteId=$siteId');
      final response = await ApiService.getRealTimeDetails(accessToken, siteId);
      print('DEBUG: DashService - API response received. Keys: ${response.keys}');
      print('DEBUG: DashService - API response data: $response');

      // 3. Convert response to model
      print('DEBUG: DashService - Converting response to DashRealTimeDetailsModel');
      final realTimeDetails = DashRealTimeDetailsModel.fromJson(response);
      print('DEBUG: DashService - Model conversion successful');
      print('DEBUG: DashService - Site ID: ${realTimeDetails.siteId}, Site Name: ${realTimeDetails.siteName}');
      print('DEBUG: DashService - Stations count: ${realTimeDetails.stations?.length ?? 0}');

      return realTimeDetails;
    } on UnauthorizedException {
      // Re-throw UnauthorizedException so it can be handled by the bloc
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: DashService - ERROR: $e');
      print('DEBUG: DashService - Stack trace: $stackTrace');
      throw Exception('Failed to get real-time details: $e');
    }
  }

  // Get latest station parameters
  static Future<LatestStationParametersModel> getLatestStationParameters() async {
    try {
      print('DEBUG: DashService - getLatestStationParameters called');
      
      final accessToken = AuthService.getAccessToken();
      if (accessToken == null) {
        print('DEBUG: DashService - ERROR: Access token is null');
        throw UnauthorizedException('User not authenticated. Please login again.');
      }
      
      final siteId = AuthService.getSiteId();
      if (siteId == null) {
        print('DEBUG: DashService - ERROR: Site ID is null');
        throw UnauthorizedException('Site ID not found. Please login again.');
      }
      
      print('DEBUG: DashService - Calling ApiService.getLatestStationParameters with siteId=$siteId');
      final response = await ApiService.getLatestStationParameters(accessToken, siteId);
      print('DEBUG: DashService - Latest params API response received. Count: ${response.length}');
      print('DEBUG: DashService - Latest params response data: $response');
      
      // Log first item structure to see what fields are available
      if (response.isNotEmpty) {
        final firstItem = response[0] as Map<String, dynamic>;
        print('DEBUG: DashService - First response item keys: ${firstItem.keys.toList()}');
        print('DEBUG: DashService - First response item: $firstItem');
        print('DEBUG: DashService - Checking for station_param_id: ${firstItem.containsKey('station_param_id')}');
        print('DEBUG: DashService - station_param_id value: ${firstItem['station_param_id']}');
        print('DEBUG: DashService - Checking for stationParamId: ${firstItem.containsKey('stationParamId')}');
        print('DEBUG: DashService - stationParamId value: ${firstItem['stationParamId']}');
      }
      
      final latestParams = LatestStationParametersModel.fromJson(response);
      print('DEBUG: DashService - Latest params model conversion successful');
      print('DEBUG: DashService - Parsed parameters count: ${latestParams.parameters?.length ?? 0}');
      if (latestParams.parameters != null && latestParams.parameters!.isNotEmpty) {
        for (var i = 0; i < latestParams.parameters!.length && i < 3; i++) {
          final param = latestParams.parameters![i];
          print('DEBUG: DashService - Parameter $i: stationParamId=${param.stationParamId}, parameterName=${param.parameterName}, latestValue=${param.latestValue}, unit=${param.unit}');
        }
      }
      
      return latestParams;
    } on UnauthorizedException {
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: DashService - ERROR: $e');
      print('DEBUG: DashService - Stack trace: $stackTrace');
      throw Exception('Failed to get latest station parameters: $e');
    }
  }

  // Get standard deviation for today
  static Future<StdDevResponseModel> getStdDevToday() async {
    try {
      print('DEBUG: DashService - getStdDevToday called');
      
      final accessToken = AuthService.getAccessToken();
      if (accessToken == null) {
        print('DEBUG: DashService - ERROR: Access token is null');
        throw UnauthorizedException('User not authenticated. Please login again.');
      }
      
      final siteId = AuthService.getSiteId();
      if (siteId == null) {
        print('DEBUG: DashService - ERROR: Site ID is null');
        throw UnauthorizedException('Site ID not found. Please login again.');
      }
      
      print('DEBUG: DashService - Calling ApiService.getStdDevToday with siteId=$siteId');
      final response = await ApiService.getStdDevToday(accessToken, siteId);
      print('DEBUG: DashService - StdDev API response received');
      print('DEBUG: DashService - StdDev response data: $response');
      
      // Handle response that might be wrapped in 'data' field
      Map<String, dynamic> responseData = response;
      if (response.containsKey('data') && response['data'] is Map) {
        responseData = response['data'] as Map<String, dynamic>;
        print('DEBUG: DashService - StdDev response wrapped in data field');
      }
      
      final stdDevModel = StdDevResponseModel.fromJson(responseData);
      print('DEBUG: DashService - StdDev model conversion successful. Records: ${stdDevModel.recordsFound}');
      print('DEBUG: DashService - StdDev data count: ${stdDevModel.data?.length ?? 0}');
      if (stdDevModel.data != null && stdDevModel.data!.isNotEmpty) {
        print('DEBUG: DashService - First stddev: stationId=${stdDevModel.data!.first.stationId}, stationParamId=${stdDevModel.data!.first.stationParamId}, stddevToday=${stdDevModel.data!.first.stddevToday}');
      }
      
      return stdDevModel;
    } on UnauthorizedException {
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: DashService - ERROR: $e');
      print('DEBUG: DashService - Stack trace: $stackTrace');
      throw Exception('Failed to get stddev: $e');
    }
  }

  // Get 7-day standard deviation for a specific station parameter
  static Future<StdDev7DaysResponseModel> getStdDev7Days(
    int stationId,
    int stationParamId,
  ) async {
    try {
      print('DEBUG: DashService - getStdDev7Days called');
      print('DEBUG: DashService - Station ID: $stationId, Station Param ID: $stationParamId');
      
      final accessToken = AuthService.getAccessToken();
      if (accessToken == null) {
        print('DEBUG: DashService - ERROR: Access token is null');
        throw UnauthorizedException('User not authenticated. Please login again.');
      }
      
      final siteId = AuthService.getSiteId();
      if (siteId == null) {
        print('DEBUG: DashService - ERROR: Site ID is null');
        throw UnauthorizedException('Site ID not found. Please login again.');
      }
      
      print('DEBUG: DashService - Calling ApiService.getStdDev7Days');
      final response = await ApiService.getStdDev7Days(
        accessToken,
        siteId,
        stationId,
        stationParamId,
      );
      print('DEBUG: DashService - StdDev7Days API response received');
      
      final stdDev7DaysModel = StdDev7DaysResponseModel.fromJson(response);
      print('DEBUG: DashService - StdDev7Days model conversion successful. Records: ${stdDev7DaysModel.recordsFound}');
      
      return stdDev7DaysModel;
    } on UnauthorizedException {
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: DashService - ERROR: $e');
      print('DEBUG: DashService - Stack trace: $stackTrace');
      throw Exception('Failed to get stddev 7days: $e');
    }
  }
}

