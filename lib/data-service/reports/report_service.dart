import '../../data-service/api_service.dart';
import '../../data-service/auth/auth_service.dart';
import '../../data-service/exceptions/unauthorized_exception.dart';
import 'package:intl/intl.dart';

class ReportService {
  // Export CSV report
  static Future<List<int>> exportCsvReport({
    required String fromDate,
    required String toDate,
    required String timeInterval,
    required int stationId,
    String? stationParamId,
    String? monitoringTypeId,
  }) async {
    try {
      print('DEBUG: ReportService - exportCsvReport called');
      
      final accessToken = AuthService.getAccessToken();
      if (accessToken == null) {
        print('DEBUG: ReportService - ERROR: Access token is null');
        throw UnauthorizedException('User not authenticated. Please login again.');
      }
      
      final siteId = AuthService.getSiteId();
      if (siteId == null) {
        print('DEBUG: ReportService - ERROR: Site ID is null');
        throw UnauthorizedException('Site ID not found. Please login again.');
      }
      
      // Build request body
      final body = <String, String>{
        'from_date': fromDate,
        'to_date': toDate,
        'time_interval': timeInterval,
        'station_id': stationId.toString(),
        'station_param_id': stationParamId ?? 'all',
        'monitoring_type_id': monitoringTypeId ?? 'all',
      };
      
      print('DEBUG: ReportService - Request body: $body');
      print('DEBUG: ReportService - Calling ApiService.exportCsvReport');
      
      final csvBytes = await ApiService.exportCsvReport(accessToken, siteId, body);
      
      print('DEBUG: ReportService - CSV export successful, received ${csvBytes.length} bytes');
      
      return csvBytes;
    } on UnauthorizedException {
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: ReportService - ERROR: $e');
      print('DEBUG: ReportService - Stack trace: $stackTrace');
      throw Exception('Failed to export CSV report: $e');
    }
  }

  // Export PDF report
  static Future<List<int>> exportPdfReport({
    required String fromDate,
    required String toDate,
    required String timeInterval,
    required int stationId,
    String? stationParamId,
    String? monitoringTypeId,
  }) async {
    try {
      print('DEBUG: ReportService - exportPdfReport called');
      
      final accessToken = AuthService.getAccessToken();
      if (accessToken == null) {
        print('DEBUG: ReportService - ERROR: Access token is null');
        throw UnauthorizedException('User not authenticated. Please login again.');
      }
      
      final siteId = AuthService.getSiteId();
      if (siteId == null) {
        print('DEBUG: ReportService - ERROR: Site ID is null');
        throw UnauthorizedException('Site ID not found. Please login again.');
      }
      
      // Build request body
      final body = <String, String>{
        'from_date': fromDate,
        'to_date': toDate,
        'time_interval': timeInterval,
        'station_id': stationId.toString(),
        'station_param_id': stationParamId ?? 'all',
        'monitoring_type_id': monitoringTypeId ?? 'all',
      };
      
      print('DEBUG: ReportService - Request body: $body');
      print('DEBUG: ReportService - Calling ApiService.exportPdfReport');
      
      final pdfBytes = await ApiService.exportPdfReport(accessToken, siteId, body);
      
      print('DEBUG: ReportService - PDF export successful, received ${pdfBytes.length} bytes');
      
      return pdfBytes;
    } on UnauthorizedException {
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: ReportService - ERROR: $e');
      print('DEBUG: ReportService - Stack trace: $stackTrace');
      throw Exception('Failed to export PDF report: $e');
    }
  }

  // Format date to ISO format with timezone
  static String formatDateWithTimezone(DateTime date, bool isStartOfDay) {
    // Format: 2025-11-29T00:00:00+05:30 or 2025-11-29T23:59:59+05:30
    final dateStr = DateFormat('yyyy-MM-dd').format(date);
    final timeStr = isStartOfDay ? '00:00:00' : '23:59:59';
    return '${dateStr}T$timeStr+05:30';
  }

  // Convert time interval to API format
  static String convertTimeInterval(String interval) {
    switch (interval) {
      case '1 Hour':
        return '1hr';
      case '15 min':
        return '15min';
      case '1 day':
        return '1day';
      default:
        return '1hr';
    }
  }

  // Format date for exceedance report (different format: space instead of T)
  static String formatDateForExceedance(DateTime date, bool isStartOfDay) {
    // Format: 2025-11-29 00:00:00+05:30 or 2025-11-29 23:59:59+05:30
    final dateStr = DateFormat('yyyy-MM-dd').format(date);
    final timeStr = isStartOfDay ? '00:00:00' : '23:59:59';
    return '$dateStr $timeStr+05:30';
  }

  // Get exceedance report daily
  static Future<List<int>> getExceedanceReportDaily({
    required String fromDate,
    required String toDate,
    required int stationId,
    required int stationParamId,
  }) async {
    try {
      print('DEBUG: ReportService - getExceedanceReportDaily called');
      
      final accessToken = AuthService.getAccessToken();
      if (accessToken == null) {
        print('DEBUG: ReportService - ERROR: Access token is null');
        throw UnauthorizedException('User not authenticated. Please login again.');
      }
      
      final siteId = AuthService.getSiteId();
      if (siteId == null) {
        print('DEBUG: ReportService - ERROR: Site ID is null');
        throw UnauthorizedException('Site ID not found. Please login again.');
      }
      
      print('DEBUG: ReportService - Calling ApiService.getExceedanceReportDaily');
      
      final jsonData = await ApiService.getExceedanceReportDaily(
        accessToken,
        siteId,
        stationId,
        stationParamId,
        fromDate,
        toDate,
      );
      
      print('DEBUG: ReportService - Exceedance report successful, received ${jsonData.length} bytes');
      
      return jsonData;
    } on UnauthorizedException {
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: ReportService - ERROR: $e');
      print('DEBUG: ReportService - Stack trace: $stackTrace');
      throw Exception('Failed to get exceedance report: $e');
    }
  }

  // Format date for data availability (just date, no time)
  static String formatDateForDataAvailability(DateTime date) {
    // Format: 2025-11-29
    return DateFormat('yyyy-MM-dd').format(date);
  }

  // Get data availability report
  static Future<List<int>> getDataAvailability({
    required String fromDate,
    required String toDate,
    required int stationId,
    int? monitoringTypeId,
    int? parameterId,
  }) async {
    try {
      print('DEBUG: ReportService - getDataAvailability called');
      
      final accessToken = AuthService.getAccessToken();
      if (accessToken == null) {
        print('DEBUG: ReportService - ERROR: Access token is null');
        throw UnauthorizedException('User not authenticated. Please login again.');
      }
      
      final siteId = AuthService.getSiteId();
      if (siteId == null) {
        print('DEBUG: ReportService - ERROR: Site ID is null');
        throw UnauthorizedException('Site ID not found. Please login again.');
      }
      
      // Build request body - only include optional parameters if they are provided
      final body = <String, dynamic>{
        'site_id': siteId,
        'from_date': fromDate,
        'to_date': toDate,
        'station_id': stationId,
      };
      
      // Only add monitoring_type_id if provided
      if (monitoringTypeId != null) {
        body['monitoring_type_id'] = monitoringTypeId;
      }
      
      // Only add parameter_id if provided
      if (parameterId != null) {
        body['parameter_id'] = parameterId;
      }
      
      print('DEBUG: ReportService - Request body: $body');
      print('DEBUG: ReportService - Calling ApiService.getDataAvailability');
      
      final jsonData = await ApiService.getDataAvailability(
        accessToken,
        siteId,
        body,
      );
      
      print('DEBUG: ReportService - Data availability successful, received ${jsonData.length} bytes');
      
      return jsonData;
    } on UnauthorizedException {
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: ReportService - ERROR: $e');
      print('DEBUG: ReportService - Stack trace: $stackTrace');

      final message = e.toString();
      String userMessage = 'Failed to get data availability.';

      // Friendlier messages for common network issues
      if (message.contains('SocketException') ||
          message.contains('connection abort') ||
          message.contains('ClientException')) {
        userMessage =
            'Network error while generating the data availability report. '
            'Please check your internet connection and try again. '
            'If the issue persists, try a smaller date range.';
      }

      throw Exception(userMessage);
    }
  }

  // Get offline report (site status)
  static Future<List<int>> getOfflineReport({
    required String startDate,
    required String endDate,
  }) async {
    try {
      print('DEBUG: ReportService - getOfflineReport called');
      
      final accessToken = AuthService.getAccessToken();
      if (accessToken == null) {
        print('DEBUG: ReportService - ERROR: Access token is null');
        throw UnauthorizedException('User not authenticated. Please login again.');
      }
      
      final siteId = AuthService.getSiteId();
      if (siteId == null) {
        print('DEBUG: ReportService - ERROR: Site ID is null');
        throw UnauthorizedException('Site ID not found. Please login again.');
      }
      
      print('DEBUG: ReportService - Calling ApiService.getOfflineReport');
      
      final jsonData = await ApiService.getOfflineReport(
        accessToken,
        siteId,
        startDate,
        endDate,
      );
      
      print('DEBUG: ReportService - Offline report successful, received ${jsonData.length} bytes');
      
      return jsonData;
    } on UnauthorizedException {
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: ReportService - ERROR: $e');
      print('DEBUG: ReportService - Stack trace: $stackTrace');
      throw Exception('Failed to get offline report: $e');
    }
  }

  // Export raw data report
  static Future<List<int>> exportRawData({
    required String fromDate,
    required String toDate,
    required int stationId,
    required int stationParamId,
    required String bucket,
  }) async {
    try {
      print('DEBUG: ReportService - exportRawData called');
      
      final accessToken = AuthService.getAccessToken();
      if (accessToken == null) {
        print('DEBUG: ReportService - ERROR: Access token is null');
        throw UnauthorizedException('User not authenticated. Please login again.');
      }
      
      final siteId = AuthService.getSiteId();
      if (siteId == null) {
        print('DEBUG: ReportService - ERROR: Site ID is null');
        throw UnauthorizedException('Site ID not found. Please login again.');
      }
      
      // Build request parameters (for GET query string)
      final params = <String, dynamic>{
        'station_id': stationId,
        'station_param_id': stationParamId,
        'from_date': fromDate,
        'to_date': toDate,
        'bucket': bucket,
      };
      
      print('DEBUG: ReportService - Request params: $params');
      print('DEBUG: ReportService - Calling ApiService.exportRawData');
      
      final csvGzBytes = await ApiService.exportRawData(accessToken, siteId, params);
      
      print('DEBUG: ReportService - Raw data export successful, received ${csvGzBytes.length} bytes');
      
      return csvGzBytes;
    } on UnauthorizedException {
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: ReportService - ERROR: $e');
      print('DEBUG: ReportService - Stack trace: $stackTrace');
      throw Exception('Failed to export raw data: $e');
    }
  }
}

