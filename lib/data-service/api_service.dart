import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'exceptions/unauthorized_exception.dart';

class ApiService {
  static const String baseUrl = 'https://cpcbapi.enwise.in/api/';
  static const Duration requestTimeout = Duration(seconds: 30); // 30 second timeout
  static const int maxRetries = 3; // Maximum number of retries for network errors
  
  // Login endpoint
  static Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      print('DEBUG: ApiService.login - Making POST request to ${baseUrl}user/login');
      print('DEBUG: Request body: username=$username');
      
      // Create form-urlencoded body
      final body = {
        'grant_type': 'password',
        'username': username,
        'password': password,
        'scope': '',
        'client_id': '',
        'client_secret': '',
      };
      
      final response = await _retryHttpRequest(
        () => http.post(
          Uri.parse('${baseUrl}user/login'),
          headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: body,
        ),
      );

      print('DEBUG: ApiService.login - Response status: ${response.statusCode}');
      print('DEBUG: ApiService.login - Response body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Login failed: ${response.statusCode} - ${response.body}');
      }
    } on TimeoutException catch (e) {
      print('DEBUG: ApiService.login - Timeout error: $e');
      throw Exception('Login request timed out. Please check your internet connection and try again.');
    } on SocketException catch (e) {
      print('DEBUG: ApiService.login - Network error: $e');
      throw Exception('Unable to reach the server. Please check your internet connection and try again.');
    } catch (e) {
      print('DEBUG: ApiService.login - Error: $e');
      throw Exception('Login error: $e');
    }
  }

  // Get site summary using access token
  static Future<Map<String, dynamic>> getSiteSummary(String accessToken) async {
    try {
      final response = await http.get(
        Uri.parse('${baseUrl}site/summary'),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        
        // Check if the response has status_code 200
        if (responseData['status_code'] == 200) {
          return responseData;
        } else {
          throw Exception('API returned error: ${responseData['detail'] ?? responseData['error'] ?? 'Unknown error'}');
        }
      } else if (response.statusCode == 401) {
        throw UnauthorizedException('Invalid credentials or session expired');
      } else {
        throw Exception('Failed to get site summary: ${response.statusCode} - ${response.body}');
      }
    } on UnauthorizedException {
      // Re-throw UnauthorizedException so it can be handled properly
      rethrow;
    } catch (e) {
      throw Exception('Site summary error: $e');
    }
  }

  // Get real-time dashboard details using access token and site ID
  static Future<Map<String, dynamic>> getRealTimeDetails(String accessToken, int siteId) async {
    try {
      print('DEBUG: ApiService - getRealTimeDetails called');
      print('DEBUG: ApiService - Site ID: $siteId (type: ${siteId.runtimeType})');
      
      // Endpoint format - try /site/realtime first (site_id may be inferred from token)
      // If this doesn't work, try /site/{site_id}/realtime or /sites/{site_id}/realtime
      final url = '${baseUrl}sites/$siteId/stations-parameters';
      print('DEBUG: ApiService - Making GET request to $url');
      print('DEBUG: ApiService - Full URL: $url');
      print('DEBUG: ApiService - Site ID available (but may not be in path): $siteId');
      
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Accept': 'application/json',
        },
      );

      print('DEBUG: ApiService - Response status: ${response.statusCode}');
      print('DEBUG: ApiService - Response headers: ${response.headers}');
      print('DEBUG: ApiService - Response body length: ${response.body.length}');
      print('DEBUG: ApiService - Response body: ${response.body}');

      if (response.statusCode == 200) {
        print('DEBUG: ApiService - Parsing JSON response');
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        print('DEBUG: ApiService - Parsed response keys: ${responseData.keys}');
        
        // Check if the response has status_code 200 (if present)
        if (responseData.containsKey('status_code')) {
          print('DEBUG: ApiService - Response has status_code: ${responseData['status_code']}');
          if (responseData['status_code'] == 200) {
            // Return the data field if nested, otherwise return the whole response
            final data = responseData['data'] ?? responseData;
            print('DEBUG: ApiService - Returning data with keys: ${(data as Map).keys}');
            return Map<String, dynamic>.from(data);
          } else {
            print('DEBUG: ApiService - ERROR: status_code is not 200');
            throw Exception('API returned error: ${responseData['detail'] ?? responseData['error'] ?? 'Unknown error'}');
          }
        }
        
        // If no status_code, assume success and return the response
        print('DEBUG: ApiService - No status_code found, returning full response');
        return responseData;
      } else if (response.statusCode == 401) {
        print('DEBUG: ApiService - ERROR: 401 Unauthorized');
        throw UnauthorizedException('Invalid credentials or session expired');
      } else {
        print('DEBUG: ApiService - ERROR: HTTP status ${response.statusCode}');
        throw Exception('Failed to get real-time details: ${response.statusCode} - ${response.body}');
      }
    } on UnauthorizedException {
      // Re-throw UnauthorizedException so it can be handled properly
      print('DEBUG: ApiService - Re-throwing UnauthorizedException');
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: ApiService - ERROR: $e');
      print('DEBUG: ApiService - Stack trace: $stackTrace');
      throw Exception('Real-time details error: $e');
    }
  }

  // Get latest station parameters using access token and site ID
  static Future<List<dynamic>> getLatestStationParameters(String accessToken, int siteId) async {
    try {
      print('DEBUG: ApiService - getLatestStationParameters called');
      print('DEBUG: ApiService - Site ID: $siteId');
      
      final url = '${baseUrl}site/$siteId/latest-station-parameters';
      print('DEBUG: ApiService - Making GET request to $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Accept': 'application/json',
        },
      );

      print('DEBUG: ApiService - Latest params response status: ${response.statusCode}');
      print('DEBUG: ApiService - Latest params response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        // Response is a list, not an object
        if (responseData is List) {
          return responseData;
        } else {
          throw Exception('Unexpected response format: expected List');
        }
      } else if (response.statusCode == 401) {
        print('DEBUG: ApiService - ERROR: 401 Unauthorized');
        throw UnauthorizedException('Invalid credentials or session expired');
      } else {
        print('DEBUG: ApiService - ERROR: HTTP status ${response.statusCode}');
        throw Exception('Failed to get latest station parameters: ${response.statusCode} - ${response.body}');
      }
    } on UnauthorizedException {
      print('DEBUG: ApiService - Re-throwing UnauthorizedException');
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: ApiService - ERROR: $e');
      print('DEBUG: ApiService - Stack trace: $stackTrace');
      throw Exception('Latest station parameters error: $e');
    }
  }

  // Get standard deviation for site
  static Future<Map<String, dynamic>> getStdDevToday(String accessToken, int siteId) async {
    try {
      print('DEBUG: ApiService - getStdDevToday called');
      print('DEBUG: ApiService - Site ID: $siteId');
      
      final url = '${baseUrl}site-station-parameter-stddev-today/$siteId';
      print('DEBUG: ApiService - Making GET request to $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Accept': 'application/json',
        },
      );

      print('DEBUG: ApiService - StdDev response status: ${response.statusCode}');
      print('DEBUG: ApiService - StdDev response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        return responseData;
      } else if (response.statusCode == 401) {
        print('DEBUG: ApiService - ERROR: 401 Unauthorized');
        throw UnauthorizedException('Invalid credentials or session expired');
      } else {
        print('DEBUG: ApiService - ERROR: HTTP status ${response.statusCode}');
        throw Exception('Failed to get stddev: ${response.statusCode} - ${response.body}');
      }
    } on UnauthorizedException {
      print('DEBUG: ApiService - Re-throwing UnauthorizedException');
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: ApiService - ERROR: $e');
      print('DEBUG: ApiService - Stack trace: $stackTrace');
      throw Exception('StdDev error: $e');
    }
  }

  // Get 7-day standard deviation for a specific station parameter
  static Future<Map<String, dynamic>> getStdDev7Days(
    String accessToken,
    int siteId,
    int stationId,
    int stationParamId,
  ) async {
    try {
      print('DEBUG: ApiService - getStdDev7Days called');
      print('DEBUG: ApiService - Site ID: $siteId, Station ID: $stationId, Station Param ID: $stationParamId');
      
      final url = '${baseUrl}site-station-parameter-stddev/$siteId?station_id=$stationId&station_param_id=$stationParamId';
      print('DEBUG: ApiService - Making GET request to $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Accept': 'application/json',
        },
      );

      print('DEBUG: ApiService - StdDev7Days response status: ${response.statusCode}');
      print('DEBUG: ApiService - StdDev7Days response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        return responseData;
      } else if (response.statusCode == 401) {
        print('DEBUG: ApiService - ERROR: 401 Unauthorized');
        throw UnauthorizedException('Invalid credentials or session expired');
      } else {
        print('DEBUG: ApiService - ERROR: HTTP status ${response.statusCode}');
        throw Exception('Failed to get stddev 7days: ${response.statusCode} - ${response.body}');
      }
    } on UnauthorizedException {
      print('DEBUG: ApiService - Re-throwing UnauthorizedException');
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: ApiService - ERROR: $e');
      print('DEBUG: ApiService - Stack trace: $stackTrace');
      throw Exception('StdDev 7days error: $e');
    }
  }

  // Helper method to retry HTTP requests on network errors
  static Future<http.Response> _retryHttpRequest(
    Future<http.Response> Function() request, {
    int retries = maxRetries,
  }) async {
    int attempt = 0;
    while (attempt < retries) {
      try {
        final response = await request().timeout(requestTimeout);
        return response;
      } on TimeoutException catch (e) {
        attempt++;
        if (attempt >= retries) {
          throw Exception('Request timed out. Please check your internet connection and try again.');
        }
        print('DEBUG: ApiService - Timeout error (attempt $attempt/$retries): $e');
        await Future.delayed(Duration(seconds: attempt * 2));
      } on SocketException catch (e) {
        attempt++;
        if (attempt >= retries) {
          throw Exception('Network connection failed. Please check your internet connection and try again.');
        }
        print('DEBUG: ApiService - Network error (attempt $attempt/$retries): $e');
        // Wait before retrying (exponential backoff)
        await Future.delayed(Duration(seconds: attempt * 2));
      } on HttpException catch (e) {
        attempt++;
        if (attempt >= retries) {
          throw Exception('Connection error. Please try again later.');
        }
        print('DEBUG: ApiService - HTTP error (attempt $attempt/$retries): $e');
        await Future.delayed(Duration(seconds: attempt * 2));
      } catch (e) {
        // For other errors, don't retry
        rethrow;
      }
    }
    throw Exception('Failed after $retries attempts');
  }

  // Get site dashboard details
  static Future<Map<String, dynamic>> getSiteDashboardDetails(String accessToken, int siteId) async {
    try {
      print('DEBUG: ApiService - getSiteDashboardDetails called for siteId: $siteId');
      final url = '${baseUrl}site/dashboard/details/$siteId';
      print('DEBUG: ApiService - Making GET request to $url');

      final response = await _retryHttpRequest(
        () => http.get(
          Uri.parse(url),
          headers: {
            'Authorization': 'Bearer $accessToken',
            'Accept': 'application/json',
          },
        ),
      );

      print('DEBUG: ApiService - Site dashboard details response status: ${response.statusCode}');
      print('DEBUG: ApiService - Site dashboard details response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        return responseData;
      } else if (response.statusCode == 401) {
        throw UnauthorizedException('Invalid credentials or session expired');
      } else {
        throw Exception('Failed to get site dashboard details: ${response.statusCode} - ${response.body}');
      }
    } on UnauthorizedException {
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: ApiService - getSiteDashboardDetails Error: $e');
      print('DEBUG: ApiService - Stack trace: $stackTrace');
      
      // Provide user-friendly error messages
      String errorMessage = 'Failed to load site details';
      if (e.toString().contains('Network') || e.toString().contains('connection')) {
        errorMessage = 'Network connection error. Please check your internet connection and try again.';
      } else if (e.toString().contains('timeout') || e.toString().contains('Timeout')) {
        errorMessage = 'Request timed out. Please check your internet connection and try again.';
      } else if (e.toString().contains('Socket') || e.toString().contains('connection abort')) {
        errorMessage = 'Connection interrupted. Please check your internet connection and try again.';
      }
      
      throw Exception(errorMessage);
    }
  }

  // Get devices for a site
  static Future<Map<String, dynamic>> getDevices(String accessToken, int siteId) async {
    try {
      print('DEBUG: ApiService - getDevices called for siteId: $siteId');
      final url = '${baseUrl}device/$siteId/devices';
      print('DEBUG: ApiService - Making GET request to $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Accept': 'application/json',
        },
      );

      print('DEBUG: ApiService - Devices response status: ${response.statusCode}');
      print('DEBUG: ApiService - Devices response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        return responseData;
      } else if (response.statusCode == 401) {
        throw UnauthorizedException('Invalid credentials or session expired');
      } else {
        throw Exception('Failed to get devices: ${response.statusCode} - ${response.body}');
      }
    } on UnauthorizedException {
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: ApiService - getDevices Error: $e');
      print('DEBUG: ApiService - Stack trace: $stackTrace');
      throw Exception('Devices error: $e');
    }
  }

  // Export CSV report
  static Future<List<int>> exportCsvReport(
    String accessToken,
    int siteId,
    Map<String, dynamic> body,
  ) async {
    try {
      print('DEBUG: ApiService - exportCsvReport called');
      print('DEBUG: ApiService - Site ID: $siteId');
      print('DEBUG: ApiService - Request body: $body');
      
      final url = '${baseUrl}sensor-data-report/export-csv-gz/$siteId';
      print('DEBUG: ApiService - Making POST request to $url');
      
      // http.post with Map<String, String> automatically encodes as form-urlencoded
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/x-www-form-urlencoded',
          'Accept': 'application/octet-stream',
        },
        body: body,
      );

      print('DEBUG: ApiService - CSV export response status: ${response.statusCode}');
      print('DEBUG: ApiService - CSV export response headers: ${response.headers}');
      print('DEBUG: ApiService - CSV export response body length: ${response.bodyBytes.length}');

      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else if (response.statusCode == 401) {
        print('DEBUG: ApiService - ERROR: 401 Unauthorized');
        throw UnauthorizedException('Invalid credentials or session expired');
      } else {
        print('DEBUG: ApiService - ERROR: HTTP status ${response.statusCode}');
        throw Exception('Failed to export CSV: ${response.statusCode} - ${response.body}');
      }
    } on UnauthorizedException {
      print('DEBUG: ApiService - Re-throwing UnauthorizedException');
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: ApiService - ERROR: $e');
      print('DEBUG: ApiService - Stack trace: $stackTrace');
      throw Exception('CSV export error: $e');
    }
  }

  // Export PDF report
  static Future<List<int>> exportPdfReport(
    String accessToken,
    int siteId,
    Map<String, dynamic> body,
  ) async {
    try {
      print('DEBUG: ApiService - exportPdfReport called');
      print('DEBUG: ApiService - Site ID: $siteId');
      print('DEBUG: ApiService - Request body: $body');
      
      final url = '${baseUrl}sensor-data-report/export-pdf/$siteId';
      print('DEBUG: ApiService - Making POST request to $url');
      
      // http.post with Map<String, String> automatically encodes as form-urlencoded
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/x-www-form-urlencoded',
          'Accept': 'application/pdf',
        },
        body: body,
      );

      print('DEBUG: ApiService - PDF export response status: ${response.statusCode}');
      print('DEBUG: ApiService - PDF export response headers: ${response.headers}');
      print('DEBUG: ApiService - PDF export response body length: ${response.bodyBytes.length}');

      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else if (response.statusCode == 401) {
        print('DEBUG: ApiService - ERROR: 401 Unauthorized');
        throw UnauthorizedException('Invalid credentials or session expired');
      } else {
        print('DEBUG: ApiService - ERROR: HTTP status ${response.statusCode}');
        throw Exception('Failed to export PDF: ${response.statusCode} - ${response.body}');
      }
    } on UnauthorizedException {
      print('DEBUG: ApiService - Re-throwing UnauthorizedException');
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: ApiService - ERROR: $e');
      print('DEBUG: ApiService - Stack trace: $stackTrace');
      throw Exception('PDF export error: $e');
    }
  }

  // Get exceedance report daily
  static Future<List<int>> getExceedanceReportDaily(
    String accessToken,
    int siteId,
    int stationId,
    int stationParamId,
    String fromDate,
    String toDate,
  ) async {
    try {
      print('DEBUG: ApiService - getExceedanceReportDaily called');
      print('DEBUG: ApiService - Site ID: $siteId');
      print('DEBUG: ApiService - Station ID: $stationId');
      print('DEBUG: ApiService - Station Param ID: $stationParamId');
      print('DEBUG: ApiService - From Date: $fromDate');
      print('DEBUG: ApiService - To Date: $toDate');
      
      // URL: /exceedance-report-daily/{site_id}/{station_id}/{station_param_id}
      // URL encode the dates
      final encodedFromDate = Uri.encodeComponent(fromDate);
      final encodedToDate = Uri.encodeComponent(toDate);
      final url = '${baseUrl}exceedance-report-daily/$siteId/$stationId/$stationParamId?from_date=$encodedFromDate&to_date=$encodedToDate';
      print('DEBUG: ApiService - Making GET request to $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Accept': 'application/json',
        },
      );

      print('DEBUG: ApiService - Exceedance report response status: ${response.statusCode}');
      print('DEBUG: ApiService - Exceedance report response headers: ${response.headers}');

      if (response.statusCode == 200) {
        // The response is JSON data, we'll need to convert it to CSV then PDF
        return utf8.encode(response.body);
      } else if (response.statusCode == 401) {
        print('DEBUG: ApiService - ERROR: 401 Unauthorized');
        throw UnauthorizedException('Invalid credentials or session expired');
      } else {
        print('DEBUG: ApiService - ERROR: HTTP status ${response.statusCode}');
        throw Exception('Failed to get exceedance report: ${response.statusCode} - ${response.body}');
      }
    } on UnauthorizedException {
      print('DEBUG: ApiService - Re-throwing UnauthorizedException');
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: ApiService - ERROR: $e');
      print('DEBUG: ApiService - Stack trace: $stackTrace');
      throw Exception('Exceedance report error: $e');
    }
  }

  // Get data availability report
  static Future<List<int>> getDataAvailability(
    String accessToken,
    int siteId,
    Map<String, dynamic> body,
  ) async {
    try {
      print('DEBUG: ApiService - getDataAvailability called');
      print('DEBUG: ApiService - Site ID: $siteId');
      print('DEBUG: ApiService - Request body: $body');
      
      // Build query parameters
      final queryParams = <String, String>{};
      body.forEach((key, value) {
        if (value != null) {
          queryParams[key] = value.toString();
        }
      });
      
      final uri = Uri.parse('${baseUrl}overall/data-availability').replace(queryParameters: queryParams);
      print('DEBUG: ApiService - Making GET request to $uri');
      
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Accept': 'application/json',
        },
      );

      print('DEBUG: ApiService - Data availability response status: ${response.statusCode}');
      print('DEBUG: ApiService - Data availability response headers: ${response.headers}');

      if (response.statusCode == 200) {
        // The response is JSON data, we'll need to convert it to PDF
        return utf8.encode(response.body);
      } else if (response.statusCode == 401) {
        print('DEBUG: ApiService - ERROR: 401 Unauthorized');
        throw UnauthorizedException('Invalid credentials or session expired');
      } else {
        print('DEBUG: ApiService - ERROR: HTTP status ${response.statusCode}');
        throw Exception('Failed to get data availability: ${response.statusCode} - ${response.body}');
      }
    } on UnauthorizedException {
      print('DEBUG: ApiService - Re-throwing UnauthorizedException');
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: ApiService - ERROR: $e');
      print('DEBUG: ApiService - Stack trace: $stackTrace');
      throw Exception('Data availability error: $e');
    }
  }

  // Get offline report (site status)
  static Future<List<int>> getOfflineReport(
    String accessToken,
    int siteId,
    String startDate,
    String endDate,
  ) async {
    try {
      print('DEBUG: ApiService - getOfflineReport called');
      print('DEBUG: ApiService - Site ID: $siteId');
      print('DEBUG: ApiService - Start Date: $startDate');
      print('DEBUG: ApiService - End Date: $endDate');
      
      // Build query parameters
      final queryParams = <String, String>{
        'site_id': siteId.toString(),
        'startdate': startDate,
        'enddate': endDate,
      };
      
      final uri = Uri.parse('${baseUrl}site-status').replace(queryParameters: queryParams);
      print('DEBUG: ApiService - Making GET request to $uri');
      
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Accept': 'application/json',
        },
      );

      print('DEBUG: ApiService - Offline report response status: ${response.statusCode}');
      print('DEBUG: ApiService - Offline report response headers: ${response.headers}');

      if (response.statusCode == 200) {
        // The response is JSON data, we'll need to convert it to PDF
        return utf8.encode(response.body);
      } else if (response.statusCode == 401) {
        print('DEBUG: ApiService - ERROR: 401 Unauthorized');
        throw UnauthorizedException('Invalid credentials or session expired');
      } else {
        print('DEBUG: ApiService - ERROR: HTTP status ${response.statusCode}');
        throw Exception('Failed to get offline report: ${response.statusCode} - ${response.body}');
      }
    } on UnauthorizedException {
      print('DEBUG: ApiService - Re-throwing UnauthorizedException');
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: ApiService - ERROR: $e');
      print('DEBUG: ApiService - Stack trace: $stackTrace');
      throw Exception('Offline report error: $e');
    }
  }

  // Export raw data (CSV-GZ)
  static Future<List<int>> exportRawData(
    String accessToken,
    int siteId,
    Map<String, dynamic> params,
  ) async {
    try {
      print('DEBUG: ApiService - exportRawData called');
      print('DEBUG: ApiService - Site ID: $siteId');
      print('DEBUG: ApiService - Request params: $params');

      // Build query parameters
      final queryParams = <String, String>{};
      params.forEach((key, value) {
        if (value != null) {
          queryParams[key] = value.toString();
        }
      });

      final uri = Uri.parse('${baseUrl}raw-data/export-gz/$siteId').replace(queryParameters: queryParams);
      print('DEBUG: ApiService - Making GET request to $uri');

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Accept': 'application/json',
        },
      );

      print('DEBUG: ApiService - Raw data export response status: ${response.statusCode}');
      print('DEBUG: ApiService - Raw data export response headers: ${response.headers}');

      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else if (response.statusCode == 401) {
        print('DEBUG: ApiService - ERROR: 401 Unauthorized');
        throw UnauthorizedException('Invalid credentials or session expired');
      } else {
        print('DEBUG: ApiService - ERROR: HTTP status ${response.statusCode}');
        throw Exception('Failed to export raw data: ${response.statusCode} - ${response.body}');
      }
    } on UnauthorizedException {
      print('DEBUG: ApiService - Re-throwing UnauthorizedException');
      rethrow;
    } catch (e, stackTrace) {
      print('DEBUG: ApiService - ERROR: $e');
      print('DEBUG: ApiService - Stack trace: $stackTrace');
      throw Exception('Raw data export error: $e');
    }
  }

  // Get site alerts using access token and site ID
  static Future<Map<String, dynamic>> getSiteAlerts(String accessToken, int siteId) async {
    try {
      print('DEBUG: ApiService - getSiteAlerts called');
      print('DEBUG: ApiService - Site ID: $siteId');
      
      final url = '${baseUrl}v1/site-alerts/$siteId';
      print('DEBUG: ApiService - Making GET request to $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Accept': 'application/json',
        },
      );

      print('DEBUG: ApiService - Response status: ${response.statusCode}');
      print('DEBUG: ApiService - Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        return responseData;
      } else if (response.statusCode == 401) {
        print('DEBUG: ApiService - ERROR: 401 Unauthorized');
        throw UnauthorizedException('Invalid credentials or session expired');
      } else {
        throw Exception('Failed to get site alerts: ${response.statusCode} - ${response.body}');
      }
    } on UnauthorizedException {
      print('DEBUG: ApiService - Re-throwing UnauthorizedException');
      rethrow;
    } catch (e) {
      print('DEBUG: ApiService - Error getting site alerts: $e');
      throw Exception('Site alerts error: $e');
    }
  }
}

