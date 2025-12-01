import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import '../widgets/app_header.dart';
import '../theme/app_colors.dart';
import '../theme/typography.dart';
import '../bloc/dashboard/dash_bloc.dart';
import '../bloc/dashboard/dash_event.dart';
import '../bloc/dashboard/dash_state.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../data-service/exceptions/unauthorized_exception.dart';
import '../models/dashboard/real_site_details.dart';
import '../models/downloaded_pdf.dart';
import '../data-service/pdf_storage_service.dart';
import '../data-service/reports/report_service.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:convert';
import 'package:archive/archive.dart';
import 'package:csv/csv.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

// Helper class to track unique monitoring types
class MonitoringTypeOption {
  final MonitoringTypes monitoringType;
  final String label;
  
  MonitoringTypeOption({
    required this.monitoringType,
    required this.label,
  });
}

class ReportsView extends StatefulWidget {
  const ReportsView({super.key});

  @override
  State<ReportsView> createState() => _ReportsViewState();
}

class _ReportsViewState extends State<ReportsView> {
  bool downloading = false;
  List<DownloadedPdf> downloadedPdfs = [];
  
  // Form state
  String? selectedReport;
  Stations? selectedStation;
  MonitoringTypes? selectedMonitoringType;
  Parameters? selectedParameter; // Changed to Parameters object to get stationParamId
  DateTime? fromDate;
  DateTime? toDate;
  String? selectedTimeInterval;
  String? selectedQuickRange;

  // Report type options (hardcoded as per image)
  final List<String> reportTypes = [
    'Average Report',
    'Exceedance Report',
    'Data Availability',
    'Offline Report',
    'Raw Report',
  ];

  // Time interval options
  final List<String> timeIntervals = [
    '1 Hour',
    '15 min',
    '1 day',
  ];

  // Quick range options
  final List<String> quickRanges = ['1 Day', '7 Days', '30 Days'];

  @override
  void initState() {
    super.initState();
    // Set default values
    selectedReport = reportTypes[0];
    selectedTimeInterval = timeIntervals[0];
    selectedMonitoringType = null; // Will show "All Monitoring Types"
    selectedParameter = null; // Will show "All Parameters"
    
    // Set default dates to today
    final now = DateTime.now();
    fromDate = now;
    toDate = now;
    
    // Load downloaded PDFs
    _loadDownloadedPdfs();
    
    // Fetch stations data if not available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final dashBloc = context.read<DashBloc>();
      if (dashBloc.lastSuccessData == null) {
        dashBloc.add(const GetRealTimeDetailsRequested());
      }
    });
  }

  void _loadDownloadedPdfs() {
    setState(() {
      downloadedPdfs = PdfStorageService.getAllPdfs();
    });
  }


  Future<void> _openPdf(DownloadedPdf pdf) async {
    try {
      print('DEBUG: Attempting to open file: ${pdf.filePath}');
      print('DEBUG: File name: ${pdf.fileName}');
      
      // Handle content:// URIs (from MediaStore) differently
      String pathToOpen = pdf.filePath;
      bool isContentUri = pdf.filePath.startsWith('content://');
      
      // For Android, try native method first (works better with content URIs)
      if (Platform.isAndroid) {
        // Determine MIME type
        String? mimeType;
        if (pdf.fileName.toLowerCase().endsWith('.pdf')) {
          mimeType = 'application/pdf';
        } else if (pdf.fileName.toLowerCase().endsWith('.csv')) {
          mimeType = 'text/csv';
        } else if (pdf.fileName.toLowerCase().endsWith('.gz') || pdf.fileName.toLowerCase().endsWith('.csv.gz')) {
          mimeType = 'application/gzip';
        }
        
        print('DEBUG: Attempting to open file via native method');
        print('DEBUG: File path: $pathToOpen');
        print('DEBUG: MIME type: $mimeType');
        
        final success = await PdfStorageService.openFile(pathToOpen, mimeType);
        if (success) {
          print('DEBUG: File opened successfully via native method');
          return;
        } else {
          print('DEBUG: Native method failed, trying OpenFilex as fallback');
        }
      }
      
      // Fallback to OpenFilex for non-Android or if native method fails
      if (isContentUri) {
        // For content URIs, try OpenFilex
        print('DEBUG: File is a content URI from MediaStore');
        print('DEBUG: Using content URI directly: $pathToOpen');
      } else {
        // For file paths, verify file exists
        final file = PdfStorageService.getPdfFile(pdf.filePath);
        if (file == null) {
          print('DEBUG: File object is null');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('File not found. The file may have been deleted.'),
                backgroundColor: AppColors.rose500,
              ),
            );
            _loadDownloadedPdfs();
          }
          return;
        }
        
        final exists = await file.exists();
        print('DEBUG: File exists: $exists');
        print('DEBUG: File path: ${file.path}');
        
        if (!exists) {
          print('DEBUG: File does not exist at path: ${file.path}');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('File not found. The file may have been deleted.'),
                backgroundColor: AppColors.rose500,
              ),
            );
            _loadDownloadedPdfs();
          }
          return;
        }
        
        pathToOpen = file.path;
        print('DEBUG: Using file path: $pathToOpen');
        try {
          final fileSize = await file.length();
          print('DEBUG: File size: $fileSize bytes');
        } catch (e) {
          print('DEBUG: Could not get file size: $e');
        }
      }
      
      print('DEBUG: Calling OpenFilex.open with: $pathToOpen');
      final result = await OpenFilex.open(pathToOpen);
      
      print('DEBUG: OpenFilex result type: ${result.type}');
      print('DEBUG: OpenFilex result message: ${result.message}');
      
      if (result.type != ResultType.done) {
        print('DEBUG: Failed to open file. Type: ${result.type}, Message: ${result.message}');
        if (mounted) {
          String errorMsg = 'Unable to open file';
          if (result.message.isNotEmpty) {
            errorMsg = 'Unable to open file: ${result.message}';
          }
          
          // For .gz files, suggest using a file manager or decompressing
          if (pdf.fileName.toLowerCase().endsWith('.gz')) {
            errorMsg += '\n\nNote: This is a compressed file (.gz). You may need to decompress it first or use a file manager app to view it.';
          }
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMsg),
              backgroundColor: AppColors.rose500,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      } else {
        print('DEBUG: File opened successfully');
      }
    } catch (e, stackTrace) {
      print('DEBUG: Exception opening file: $e');
      print('DEBUG: Stack trace: $stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening file: $e'),
            backgroundColor: AppColors.rose500,
          ),
        );
      }
    }
  }

  Future<void> _sharePdf(DownloadedPdf pdf) async {
    try {
      final file = PdfStorageService.getPdfFile(pdf.filePath);
      if (file != null && await file.exists()) {
        // Determine MIME type based on file extension
        String mimeType = 'application/octet-stream';
        if (pdf.fileName.toLowerCase().endsWith('.pdf')) {
          mimeType = 'application/pdf';
        } else if (pdf.fileName.toLowerCase().endsWith('.gz')) {
          mimeType = 'application/gzip';
        } else if (pdf.fileName.toLowerCase().endsWith('.csv')) {
          mimeType = 'text/csv';
        } else if (pdf.fileName.toLowerCase().endsWith('.csv.gz')) {
          mimeType = 'application/gzip';
        }
        
        await Share.shareXFiles(
          [XFile(pdf.filePath, mimeType: mimeType)],
          subject: pdf.fileName,
          text: 'Sharing report: ${pdf.fileName}',
        );
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('PDF file not found. Cannot share.'),
              backgroundColor: AppColors.rose500,
            ),
          );
        }
      }
    } catch (e) {
      print('DEBUG: Error sharing PDF: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sharing PDF: $e'),
            backgroundColor: AppColors.rose500,
          ),
        );
      }
    }
  }

  Future<void> _deletePdf(DownloadedPdf pdf) async {
    final success = await PdfStorageService.deletePdf(pdf.id);
    if (success) {
      _loadDownloadedPdfs();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${pdf.fileName} deleted'),
            backgroundColor: AppColors.emerald500,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to delete PDF'),
            backgroundColor: AppColors.rose500,
          ),
        );
      }
    }
  }

  void _handleQuickRange(String range) {
    setState(() {
      selectedQuickRange = range;
      final now = DateTime.now();
      
      switch (range) {
        case '1 Day':
          fromDate = now.subtract(const Duration(days: 1));
          toDate = now;
          break;
        case '7 Days':
          fromDate = now.subtract(const Duration(days: 7));
          toDate = now;
          break;
        case '30 Days':
          fromDate = now.subtract(const Duration(days: 30));
          toDate = now;
          break;
      }
    });
  }

  Future<void> _selectDate(BuildContext context, bool isFromDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isFromDate ? (fromDate ?? DateTime.now()) : (toDate ?? DateTime.now()),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.emerald500,
              onPrimary: AppColors.zinc950,
              surface: AppColors.zinc900,
              onSurface: AppColors.zinc100,
            ),
            dialogBackgroundColor: AppColors.zinc900,
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isFromDate) {
          fromDate = picked;
        } else {
          toDate = picked;
        }
        selectedQuickRange = null; // Clear quick range when manually selecting dates
      });
    }
  }

  Future<void> handleDownload() async {
    // Validation: report type is required
    if (selectedReport == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a report type'),
            backgroundColor: AppColors.rose500,
          ),
        );
      }
      return;
    }

    // Validation: dates are required for all reports
    if (fromDate == null || toDate == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select from date and to date'),
            backgroundColor: AppColors.rose500,
          ),
        );
      }
      return;
    }

    // Validation: station_id is required (except for Offline Report)
    if (selectedReport != 'Offline Report' && selectedStation == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a station'),
            backgroundColor: AppColors.rose500,
          ),
        );
      }
      return;
    }

    // Special validation for Exceedance Report
    if (selectedReport == 'Exceedance Report') {
      if (selectedParameter == null || selectedParameter?.stationParamId == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please select a parameter for Exceedance Report'),
              backgroundColor: AppColors.rose500,
            ),
          );
        }
        return;
      }
    }

    // Special validation for Raw Report - exactly one parameter required
    if (selectedReport == 'Raw Report') {
      if (selectedParameter == null || selectedParameter?.stationParamId == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please select exactly one parameter for Raw Report'),
              backgroundColor: AppColors.rose500,
            ),
          );
        }
        return;
      }
    }

    setState(() => downloading = true);
    
    try {
      // Handle Offline Report (doesn't need station)
      if (selectedReport == 'Offline Report') {
        // Format dates for offline report (just date, no time)
        final startDateStr = ReportService.formatDateForDataAvailability(fromDate!);
        final endDateStr = ReportService.formatDateForDataAvailability(toDate!);
        
        print('DEBUG: ReportsView - Getting Offline Report with:');
        print('DEBUG:   startdate: $startDateStr');
        print('DEBUG:   enddate: $endDateStr');
        
        // Call offline report API
        final jsonData = await ReportService.getOfflineReport(
          startDate: startDateStr,
          endDate: endDateStr,
        );
        
        // Convert JSON to PDF and save
        await _convertJsonToPdfAndSave(jsonData, fromDate!, toDate!, 'Offline Report');
      } else {
        // Get station ID (required for all other reports)
        final stationId = selectedStation!.id ?? 0;
        if (stationId == 0) {
          throw Exception('Invalid station ID');
        }
        
        // Handle Exceedance Report differently
        if (selectedReport == 'Exceedance Report') {
          // Format dates for exceedance report (different format)
          final fromDateStr = ReportService.formatDateForExceedance(fromDate!, true);
          final toDateStr = ReportService.formatDateForExceedance(toDate!, false);
          
          // Get station_param_id (required for exceedance report)
          final stationParamId = selectedParameter?.stationParamId;
          if (stationParamId == null) {
            throw Exception('Station parameter ID is required for Exceedance Report');
          }
          
          print('DEBUG: ReportsView - Getting Exceedance Report with:');
          print('DEBUG:   from_date: $fromDateStr');
          print('DEBUG:   to_date: $toDateStr');
          print('DEBUG:   station_id: $stationId');
          print('DEBUG:   station_param_id: $stationParamId');
          
          // Call exceedance report API
          final jsonData = await ReportService.getExceedanceReportDaily(
            fromDate: fromDateStr,
            toDate: toDateStr,
            stationId: stationId,
            stationParamId: stationParamId,
          );
          
          // Convert JSON to PDF and save
          await _convertJsonToPdfAndSave(jsonData, fromDate!, toDate!, 'Exceedance Report');
        } else if (selectedReport == 'Data Availability') {
          // Format dates for data availability (just date, no time)
          final fromDateStr = ReportService.formatDateForDataAvailability(fromDate!);
          final toDateStr = ReportService.formatDateForDataAvailability(toDate!);
          
          // Get optional parameters (only include if selected)
          int? monitoringTypeId;
          if (selectedMonitoringType?.monitoringId != null) {
            monitoringTypeId = selectedMonitoringType!.monitoringId;
          }
          
          int? parameterId;
          if (selectedParameter?.id != null) {
            parameterId = selectedParameter!.id;
          }
          
          print('DEBUG: ReportsView - Getting Data Availability Report with:');
          print('DEBUG:   from_date: $fromDateStr');
          print('DEBUG:   to_date: $toDateStr');
          print('DEBUG:   station_id: $stationId');
          print('DEBUG:   monitoring_type_id: ${monitoringTypeId ?? "not provided"}');
          print('DEBUG:   parameter_id: ${parameterId ?? "not provided"}');
          
          // Call data availability API
          final jsonData = await ReportService.getDataAvailability(
            fromDate: fromDateStr,
            toDate: toDateStr,
            stationId: stationId,
            monitoringTypeId: monitoringTypeId,
            parameterId: parameterId,
          );
          
          // Convert JSON to PDF and save
          await _convertJsonToPdfAndSave(jsonData, fromDate!, toDate!, 'Data Availability');
        } else if (selectedReport == 'Raw Report') {
          // Raw Report - requires exactly one parameter
          // Format dates with timezone (same format as Average Report)
          final fromDateStr = ReportService.formatDateWithTimezone(fromDate!, true);
          final toDateStr = ReportService.formatDateWithTimezone(toDate!, false);
          
          // Get station_param_id (required for Raw Report)
          final stationParamId = selectedParameter?.stationParamId;
          if (stationParamId == null) {
            throw Exception('Station parameter ID is required for Raw Report');
          }
          
          // Bucket is fixed to "1 minute" for Raw Report
          const bucket = '1 minute';
          
          print('DEBUG: ReportsView - Exporting Raw Data (will convert to PDF) with:');
          print('DEBUG:   from_date: $fromDateStr');
          print('DEBUG:   to_date: $toDateStr');
          print('DEBUG:   station_id: $stationId');
          print('DEBUG:   station_param_id: $stationParamId');
          print('DEBUG:   bucket: $bucket');
          
          // Call API to export raw data (CSV-GZ)
          final csvGzBytes = await ReportService.exportRawData(
            fromDate: fromDateStr,
            toDate: toDateStr,
            stationId: stationId,
            stationParamId: stationParamId,
            bucket: bucket,
          );
          
          // Convert CSV-GZ to PDF and save
          await _convertCsvGzToPdfAndSave(csvGzBytes, fromDate!, toDate!);
        } else {
          // Regular CSV-GZ report (Average Report)
          // Format dates with timezone
          final fromDateStr = ReportService.formatDateWithTimezone(fromDate!, true);
          final toDateStr = ReportService.formatDateWithTimezone(fromDate!, false);
          
          // Convert time interval to API format
          final timeInterval = ReportService.convertTimeInterval(selectedTimeInterval ?? '1 Hour');
          
          // Get station_param_id (send "all" if not selected)
          final stationParamId = selectedParameter?.stationParamId?.toString();
          
          // Get monitoring_type_id (send "all" if not selected)
          final monitoringTypeId = selectedMonitoringType?.monitoringId?.toString();
          
          print('DEBUG: ReportsView - Exporting CSV-GZ (will convert to PDF) with:');
          print('DEBUG:   from_date: $fromDateStr');
          print('DEBUG:   to_date: $toDateStr');
          print('DEBUG:   time_interval: $timeInterval');
          print('DEBUG:   station_id: $stationId');
          print('DEBUG:   station_param_id: ${stationParamId ?? "all"}');
          print('DEBUG:   monitoring_type_id: ${monitoringTypeId ?? "all"}');
          
          // Call API to export CSV-GZ
          final csvGzBytes = await ReportService.exportCsvReport(
            fromDate: fromDateStr,
            toDate: toDateStr,
            timeInterval: timeInterval,
            stationId: stationId,
            stationParamId: stationParamId,
            monitoringTypeId: monitoringTypeId,
          );
          
          // Convert CSV-GZ to PDF and save
          await _convertCsvGzToPdfAndSave(csvGzBytes, fromDate!, toDate!);
        }
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Report downloaded successfully'),
            backgroundColor: AppColors.emerald500,
          ),
        );
      }
    } on UnauthorizedException catch (e) {
      print('DEBUG: ReportsView - 401 Unauthorized detected: ${e.message}');
      // Trigger logout via AuthBloc
      final authBloc = context.read<AuthBloc>();
      authBloc.add(const AuthLogoutRequested());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Session expired. Please login again.'),
            backgroundColor: AppColors.rose500,
          ),
        );
      }
    } catch (e) {
      print('DEBUG: Error downloading PDF: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error generating report: $e'),
            backgroundColor: AppColors.rose500,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => downloading = false);
      }
    }
  }

  Future<void> _convertCsvGzToPdfAndSave(List<int> csvGzBytes, DateTime fromDate, DateTime toDate) async {
    try {
      print('DEBUG: Starting CSV-GZ to PDF conversion');
      
      // Step 1: Decompress GZ file
      print('DEBUG: Decompressing GZ file...');
      final gzipDecoder = GZipDecoder();
      final decompressedBytes = gzipDecoder.decodeBytes(csvGzBytes);
      print('DEBUG: Decompressed ${csvGzBytes.length} bytes to ${decompressedBytes.length} bytes');
      
      // Step 2: Parse CSV
      print('DEBUG: Parsing CSV data...');
      final csvString = utf8.decode(decompressedBytes);
      final csvData = const CsvToListConverter().convert(csvString);
      print('DEBUG: Parsed CSV with ${csvData.length} rows');
      
      // Step 3: Generate PDF
      print('DEBUG: Generating PDF...');
      final pdf = pw.Document();
      
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (pw.Context context) {
            return [
              // Header
              pw.Header(
                level: 0,
                child: pw.Text(
                  'Sensor Data Report',
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.SizedBox(height: 20),
              
              // Report info
              pw.Text(
                'Station: ${selectedStation?.stationName ?? "All Stations"}',
                style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
              ),
              pw.Text(
                'Date Range: ${DateFormat('yyyy-MM-dd').format(fromDate)} to ${DateFormat('yyyy-MM-dd').format(toDate)}',
                style: const pw.TextStyle(fontSize: 12),
              ),
              pw.SizedBox(height: 20),
              
              // Table
              if (csvData.isNotEmpty) ...[
                pw.Table(
                  border: pw.TableBorder.all(),
                  children: [
                    // Header row
                    pw.TableRow(
                      decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                      children: csvData[0].map((cell) => 
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            cell.toString(),
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                          ),
                        )
                      ).toList(),
                    ),
                    // Data rows
                    ...csvData.skip(1).take(50).map((row) => 
                      pw.TableRow(
                        children: row.map((cell) => 
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(6),
                            child: pw.Text(
                              cell.toString(),
                              style: const pw.TextStyle(fontSize: 9),
                            ),
                          )
                        ).toList(),
                      )
                    ),
                  ],
                ),
                if (csvData.length > 51)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(top: 10),
                    child: pw.Text(
                      '... and ${csvData.length - 51} more rows',
                      style: pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic),
                    ),
                  ),
              ] else
                pw.Text('No data available', style: const pw.TextStyle(fontSize: 12)),
            ];
          },
        ),
      );
      
      // Step 4: Save PDF
      print('DEBUG: Saving PDF...');
      final pdfBytes = await pdf.save();
      
      // Generate filename
      final dateStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final stationName = selectedStation?.stationName?.replaceAll(' ', '_') ?? 'AllStations';
      final fileName = 'Report_${stationName}_$dateStr.pdf';
      
      // Get report type from selected report
      final reportType = selectedReport;
      
      // Use PdfStorageService to save and track the file
      final filePath = await PdfStorageService.savePdf(
        pdfBytes: pdfBytes,
        fileName: fileName,
        reportType: reportType,
        stationName: selectedStation?.stationName,
      );
      
      if (filePath != null) {
        print('DEBUG: PDF file saved: $filePath');
        // Reload downloaded files list
        _loadDownloadedPdfs();
      } else {
        throw Exception('Failed to save PDF file');
      }
    } catch (e, stackTrace) {
      print('DEBUG: Error converting CSV-GZ to PDF: $e');
      print('DEBUG: Stack trace: $stackTrace');
      rethrow;
    }
  }

  Future<void> _convertJsonToPdfAndSave(List<int> jsonBytes, DateTime fromDate, DateTime toDate, String reportType) async {
    try {
      print('DEBUG: Starting JSON to PDF conversion for $reportType');
      
      // Step 1: Parse JSON
      print('DEBUG: Parsing JSON data...');
      final jsonString = utf8.decode(jsonBytes);
      final jsonData = jsonDecode(jsonString);
      print('DEBUG: Parsed JSON data');
      
      // Step 2: Convert JSON to CSV-like structure for PDF
      List<List<String>> csvData = [];
      
      // Add header based on JSON structure
      if (jsonData is List && jsonData.isNotEmpty) {
        // If it's a list of objects, extract keys as headers
        final firstItem = jsonData[0];
        if (firstItem is Map) {
          csvData.add(firstItem.keys.map((k) => k.toString()).toList());
          // Add data rows
          for (var item in jsonData) {
            if (item is Map) {
              csvData.add(firstItem.keys.map((k) => item[k]?.toString() ?? '').toList());
            }
          }
        } else {
          // If it's a list of primitives
          csvData.add(['Value']);
          for (var item in jsonData) {
            csvData.add([item.toString()]);
          }
        }
      } else if (jsonData is Map) {
        // If it's a single object or nested structure
        csvData.add(['Key', 'Value']);
        jsonData.forEach((key, value) {
          if (value is Map || value is List) {
            csvData.add([key.toString(), jsonEncode(value)]);
          } else {
            csvData.add([key.toString(), value?.toString() ?? '']);
          }
        });
      } else {
        // Single value
        csvData.add(['Value']);
        csvData.add([jsonData.toString()]);
      }
      
      // Step 3: Generate PDF (reuse the CSV to PDF conversion logic)
      print('DEBUG: Generating PDF from JSON data...');
      final pdf = pw.Document();
      
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (pw.Context context) {
            return [
              // Header
              pw.Header(
                level: 0,
                child: pw.Text(
                  reportType,
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.SizedBox(height: 20),
              
              // Report info
              pw.Text(
                'Station: ${selectedStation?.stationName ?? "All Stations"}',
                style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
              ),
              if (selectedParameter != null)
                pw.Text(
                  'Parameter: ${_getParameterDisplayName(selectedParameter) ?? ""}',
                  style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                ),
              pw.Text(
                'Date Range: ${DateFormat('yyyy-MM-dd').format(fromDate)} to ${DateFormat('yyyy-MM-dd').format(toDate)}',
                style: const pw.TextStyle(fontSize: 12),
              ),
              pw.SizedBox(height: 20),
              
              // Table
              if (csvData.isNotEmpty) ...[
                pw.Table(
                  border: pw.TableBorder.all(),
                  children: [
                    // Header row
                    pw.TableRow(
                      decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                      children: csvData[0].map((cell) => 
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            cell,
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                          ),
                        )
                      ).toList(),
                    ),
                    // Data rows
                    ...csvData.skip(1).take(50).map((row) => 
                      pw.TableRow(
                        children: row.map((cell) => 
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(6),
                            child: pw.Text(
                              cell,
                              style: const pw.TextStyle(fontSize: 9),
                            ),
                          )
                        ).toList(),
                      )
                    ),
                  ],
                ),
                if (csvData.length > 51)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(top: 10),
                    child: pw.Text(
                      '... and ${csvData.length - 51} more rows',
                      style: pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic),
                    ),
                  ),
              ] else
                pw.Text('No data available', style: const pw.TextStyle(fontSize: 12)),
            ];
          },
        ),
      );
      
      // Step 4: Save PDF
      print('DEBUG: Saving PDF...');
      final pdfBytes = await pdf.save();
      
      // Generate filename
      final dateStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final stationName = selectedStation?.stationName?.replaceAll(' ', '_') ?? 'AllStations';
      final fileName = '${reportType.replaceAll(' ', '_')}_${stationName}_$dateStr.pdf';
      
      // Use PdfStorageService to save and track the file
      final filePath = await PdfStorageService.savePdf(
        pdfBytes: pdfBytes,
        fileName: fileName,
        reportType: reportType,
        stationName: selectedStation?.stationName,
      );
      
      if (filePath != null) {
        print('DEBUG: PDF file saved: $filePath');
        // Reload downloaded files list
        _loadDownloadedPdfs();
      } else {
        throw Exception('Failed to save PDF file');
      }
    } catch (e, stackTrace) {
      print('DEBUG: Error converting JSON to PDF: $e');
      print('DEBUG: Stack trace: $stackTrace');
      rethrow;
    }
  }

  // Helper method to get all unique monitoring types
  List<MonitoringTypeOption> _getMonitoringTypes(List<Stations>? stations, Stations? selectedStation) {
    if (stations == null || stations.isEmpty) return [];
    
    final Map<String, MonitoringTypeOption> uniqueTypes = {};
    
    // If a station is selected, only get monitoring types from that station
    final stationsToCheck = selectedStation != null 
        ? [selectedStation]
        : stations;
    
    for (var station in stationsToCheck) {
      if (station.monitoringTypes != null) {
        for (var mt in station.monitoringTypes!) {
          if (mt.monitoringLabel != null && mt.monitoringLabel!.isNotEmpty) {
            // Use monitoringLabel as key to ensure uniqueness
            if (!uniqueTypes.containsKey(mt.monitoringLabel)) {
              uniqueTypes[mt.monitoringLabel!] = MonitoringTypeOption(
                monitoringType: mt,
                label: mt.monitoringLabel!,
              );
            }
          }
        }
      }
    }
    
    return uniqueTypes.values.toList();
  }

  // Helper method to get available parameters based on selected station and monitoring type
  List<Parameters> _getAvailableParameters(List<Stations>? stations, Stations? selectedStation, MonitoringTypes? selectedMonitoringType) {
    if (stations == null || stations.isEmpty) return [];
    
    final List<Parameters> parameters = [];
    
    // If a station is selected, only get parameters from that station
    final stationsToCheck = selectedStation != null 
        ? [selectedStation]
        : stations;
    
    for (var station in stationsToCheck) {
      if (station.monitoringTypes != null) {
        for (var mt in station.monitoringTypes!) {
          // If monitoring type is selected, only get parameters from that type
          if (selectedMonitoringType != null && 
              mt.monitoringId != selectedMonitoringType.monitoringId) {
            continue;
          }
          
          if (mt.parameters != null) {
            for (var param in mt.parameters!) {
              // Only add if stationParamId exists (required for API)
              if (param.stationParamId != null) {
                parameters.add(param);
              }
            }
          }
        }
      }
    }
    
    return parameters;
  }

  // Helper method to get parameter display name
  String? _getParameterDisplayName(Parameters? param) {
    if (param == null) return null;
    
    // For ambient monitoring type, show "{parameter_name} - {analyser_name}"
    if (selectedMonitoringType != null &&
        selectedMonitoringType!.monitoringLabel?.toLowerCase() == 'ambient' &&
        param.parameterName != null &&
        param.analyserName != null) {
      return '${param.parameterName} - ${param.analyserName}';
    }
    
    return param.parameterName;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashBloc, DashState>(
      builder: (context, state) {
        // Get stations from cached data or current state
        List<Stations>? stations;
        
        if (state is RealTimeDetailsSuccess) {
          stations = state.realTimeDetails.stations;
        } else {
          // Try to get from bloc's cached data
          final dashBloc = context.read<DashBloc>();
          if (dashBloc.lastSuccessData != null) {
            stations = dashBloc.lastSuccessData?.stations;
          }
        }
        
        // Get available monitoring types based on selected station
        final availableMonitoringTypes = _getMonitoringTypes(stations, selectedStation);
        
        // Clear selected monitoring type if it's no longer available
        if (selectedMonitoringType != null && availableMonitoringTypes.isNotEmpty) {
          final isStillAvailable = availableMonitoringTypes.any(
            (option) => option.monitoringType.monitoringLabel == selectedMonitoringType!.monitoringLabel
          );
          if (!isStillAvailable) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  selectedMonitoringType = null;
                });
              }
            });
          }
        }

        return ListView(
          padding: EdgeInsets.only(bottom: 100.h),
          children: [
            const AppHeader(title: "Reports"),
            Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.all(24.w),
                    decoration: BoxDecoration(
                      color: AppColors.zinc900,
                      border: Border.all(color: AppColors.zinc800),
                      borderRadius: BorderRadius.circular(24.r),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black38,
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Select Report
                        _buildLabel("Select Report"),
                        _buildReportDropdown(),
                        SizedBox(height: 24.h),

                        // Station
                        _buildLabel("Station"),
                        _buildStationDropdown(stations),
                        SizedBox(height: 24.h),

                        // Monitoring Type
                        _buildLabel("Monitoring Type"),
                        _buildMonitoringTypeDropdown(availableMonitoringTypes),
                        SizedBox(height: 24.h),

                        // Parameter
                        _buildLabel("Parameter"),
                        _buildParameterDropdown(
                          _getAvailableParameters(
                            stations,
                            selectedStation,
                            selectedMonitoringType,
                          ),
                        ),
                        SizedBox(height: 24.h),

                        // From Date and To Date
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildLabel("From Date"),
                                  _buildDateField(
                                    fromDate != null
                                        ? DateFormat('yyyy-MM-dd').format(fromDate!)
                                        : 'Select Date',
                                    () => _selectDate(context, true),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildLabel("To Date"),
                                  _buildDateField(
                                    toDate != null
                                        ? DateFormat('yyyy-MM-dd').format(toDate!)
                                        : 'Select Date',
                                    () => _selectDate(context, false),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 24.h),

                        // Time Interval (not shown for Exceedance Report and Raw Report)
                        if (selectedReport != 'Exceedance Report' && selectedReport != 'Raw Report') ...[
                          _buildLabel("Time Interval"),
                          _buildTimeIntervalDropdown(),
                          SizedBox(height: 24.h),
                        ],

                        // Quick Range
                        _buildLabel("Quick Range"),
                        Row(
                          children: quickRanges.map((range) {
                            final isSelected = selectedQuickRange == range;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: range != quickRanges.last ? 8.w : 0,
                                ),
                                child: _buildQuickRangeButton(range, isSelected),
                              ),
                            );
                          }).toList(),
                        ),
                        SizedBox(height: 32.h),

                        // Generate Report Button
                        GestureDetector(
                          onTap: downloading ? null : handleDownload,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            decoration: BoxDecoration(
                              color: downloading
                                  ? AppColors.emerald900
                                  : AppColors.emerald500,
                              borderRadius: BorderRadius.circular(12.r),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.emerald500.withOpacity(0.4),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                )
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (downloading)
                                  SizedBox(
                                    width: 20.w,
                                    height: 20.h,
                                    child: const CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                else
                                  Icon(
                                    LucideIcons.refreshCw,
                                    color: Colors.white,
                                    size: 20.sp,
                                  ),
                                SizedBox(width: 12.w),
                                Text(
                                  downloading ? "Generating..." : "Generate Report",
                                  style: AppTypography.body(
                                    color: Colors.white,
                                    weight: AppTypography.fontWeightBold,
                                  ),
                                )
                              ],
                            ),
                          ),
                        )
                      ],
                    ),
                  ),

                  SizedBox(height: 32.h),
                  Center(
                    child: Text(
                      "Recently Generated",
                      style: AppTypography.caption(
                        color: AppColors.zinc600,
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  // Display all downloaded PDFs
                  if (downloadedPdfs.isEmpty)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.all(32.w),
                        child: Column(
                          children: [
                            Icon(
                              LucideIcons.fileText,
                              color: AppColors.zinc600,
                              size: 48.sp,
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              "No reports generated yet",
                              style: AppTypography.body(
                                color: AppColors.zinc500,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              "Generated reports will appear here\nand remain until you delete them",
                              textAlign: TextAlign.center,
                              style: AppTypography.caption(
                                color: AppColors.zinc600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...downloadedPdfs.map((pdf) => _buildPdfItem(pdf)).toList(),
                ],
              ),
            )
          ],
        );
      },
    );
  }

  Widget _buildLabel(String text) => Padding(
        padding: EdgeInsets.only(bottom: 8.h),
        child: Text(
          text.toUpperCase(),
          style: AppTypography.overline(
            color: AppColors.zinc500,
            weight: AppTypography.fontWeightBold,
          ),
        ),
      );

  Widget _buildReportDropdown() {
    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: AppColors.zinc900,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
          ),
          builder: (context) {
            return Container(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: reportTypes.map((type) {
                  final isSelected = selectedReport == type;
                  return InkWell(
                    onTap: () {
                      setState(() {
                        selectedReport = type;
                      });
                      Navigator.pop(context);
                    },
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 24.w,
                        vertical: 16.h,
                      ),
                      color: isSelected
                          ? AppColors.emerald500.withOpacity(0.1)
                          : Colors.transparent,
                      child: Text(
                        type,
                        style: AppTypography.body(
                          color: isSelected
                              ? AppColors.emerald400
                              : AppColors.zinc100,
                          weight: isSelected
                              ? AppTypography.fontWeightBold
                              : AppTypography.fontWeightRegular,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          },
        );
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: AppColors.zinc950,
          border: Border.all(color: AppColors.zinc800),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              selectedReport ?? 'Select Report',
              style: AppTypography.body(color: AppColors.zinc100),
            ),
            Icon(
              LucideIcons.chevronDown,
              color: AppColors.zinc500,
              size: 20.sp,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStationDropdown(List<Stations>? stations) {
    return InkWell(
      onTap: stations == null || stations.isEmpty
          ? null
          : () {
              showModalBottomSheet(
                context: context,
                backgroundColor: AppColors.zinc900,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(20.r)),
                ),
                isScrollControlled: true,
                builder: (context) {
                  return Container(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.7,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Add "All Stations" option
                        InkWell(
                          onTap: () {
                            setState(() {
                              selectedStation = null;
                              // Clear monitoring type and parameter when "All Stations" is selected
                              selectedMonitoringType = null;
                              selectedParameter = null;
                            });
                            Navigator.pop(context);
                          },
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: 24.w,
                              vertical: 16.h,
                            ),
                            color: selectedStation == null
                                ? AppColors.emerald500.withOpacity(0.1)
                                : Colors.transparent,
                            child: Text(
                              'All Stations',
                              style: AppTypography.body(
                                color: selectedStation == null
                                    ? AppColors.emerald400
                                    : AppColors.zinc100,
                                weight: selectedStation == null
                                    ? AppTypography.fontWeightBold
                                    : AppTypography.fontWeightRegular,
                              ),
                            ),
                          ),
                        ),
                        // Scrollable list of stations
                        Flexible(
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: stations.length,
                            itemBuilder: (context, index) {
                              final station = stations[index];
                              final isSelected = selectedStation?.id == station.id;
                              return InkWell(
                                onTap: () {
                                  setState(() {
                                    selectedStation = station;
                                    // Clear monitoring type and parameter when station changes
                                    selectedMonitoringType = null;
                                    selectedParameter = null;
                                  });
                                  Navigator.pop(context);
                                },
                                child: Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 24.w,
                                    vertical: 16.h,
                                  ),
                                  color: isSelected
                                      ? AppColors.emerald500.withOpacity(0.1)
                                      : Colors.transparent,
                                  child: Text(
                                    station.stationName ?? 'Unknown Station',
                                    style: AppTypography.body(
                                      color: isSelected
                                          ? AppColors.emerald400
                                          : AppColors.zinc100,
                                      weight: isSelected
                                          ? AppTypography.fontWeightBold
                                          : AppTypography.fontWeightRegular,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: AppColors.zinc950,
          border: Border.all(color: AppColors.zinc800),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              selectedStation?.stationName ?? 'All Stations',
              style: AppTypography.body(
                color: stations == null || stations.isEmpty
                    ? AppColors.zinc500
                    : AppColors.zinc100,
              ),
            ),
            Icon(
              LucideIcons.chevronDown,
              color: AppColors.zinc500,
              size: 20.sp,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonitoringTypeDropdown(List<MonitoringTypeOption> monitoringTypes) {
    return InkWell(
      onTap: monitoringTypes.isEmpty
          ? null
          : () {
              showModalBottomSheet(
                context: context,
                backgroundColor: AppColors.zinc900,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(20.r)),
                ),
                builder: (context) {
                  return Container(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Add "All Monitoring Types" option
                        InkWell(
                          onTap: () {
                            setState(() {
                              selectedMonitoringType = null;
                            });
                            Navigator.pop(context);
                          },
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: 24.w,
                              vertical: 16.h,
                            ),
                            color: selectedMonitoringType == null
                                ? AppColors.emerald500.withOpacity(0.1)
                                : Colors.transparent,
                            child: Text(
                              'All Monitoring Types',
                              style: AppTypography.body(
                                color: selectedMonitoringType == null
                                    ? AppColors.emerald400
                                    : AppColors.zinc100,
                                weight: selectedMonitoringType == null
                                    ? AppTypography.fontWeightBold
                                    : AppTypography.fontWeightRegular,
                              ),
                            ),
                          ),
                        ),
                        ...monitoringTypes.map((option) {
                          final isSelected = selectedMonitoringType?.monitoringLabel ==
                              option.monitoringType.monitoringLabel;
                          return InkWell(
                            onTap: () {
                              setState(() {
                                selectedMonitoringType = option.monitoringType;
                                // Clear parameter when monitoring type changes
                                selectedParameter = null;
                              });
                              Navigator.pop(context);
                            },
                            child: Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 24.w,
                                vertical: 16.h,
                              ),
                              color: isSelected
                                  ? AppColors.emerald500.withOpacity(0.1)
                                  : Colors.transparent,
                              child: Text(
                                option.label,
                                style: AppTypography.body(
                                  color: isSelected
                                      ? AppColors.emerald400
                                      : AppColors.zinc100,
                                  weight: isSelected
                                      ? AppTypography.fontWeightBold
                                      : AppTypography.fontWeightRegular,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  );
                },
              );
            },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: AppColors.zinc950,
          border: Border.all(color: AppColors.zinc800),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              selectedMonitoringType?.monitoringLabel ?? 'All Monitoring Types',
              style: AppTypography.body(
                color: monitoringTypes.isEmpty
                    ? AppColors.zinc500
                    : AppColors.zinc100,
              ),
            ),
            Icon(
              LucideIcons.chevronDown,
              color: AppColors.zinc500,
              size: 20.sp,
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildParameterDropdown(List<Parameters> availableParameters) {
    return InkWell(
      onTap: () {
        // Validation: station must be selected
        if (selectedStation == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Please select a station first'),
                backgroundColor: AppColors.rose500,
              ),
            );
          }
          return;
        }
        
        showModalBottomSheet(
                context: context,
                backgroundColor: AppColors.zinc900,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
                ),
                builder: (context) {
                  return Container(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Add "All Parameters" option
                        InkWell(
                          onTap: () {
                            Navigator.pop(context);
                            setState(() {
                              selectedParameter = null;
                            });
                          },
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: 24.w,
                              vertical: 16.h,
                            ),
                            color: selectedParameter == null
                                ? AppColors.emerald500.withOpacity(0.1)
                                : Colors.transparent,
                            child: Text(
                              'All Parameters',
                              style: AppTypography.body(
                                color: selectedParameter == null
                                    ? AppColors.emerald400
                                    : AppColors.zinc100,
                                weight: selectedParameter == null
                                    ? AppTypography.fontWeightBold
                                    : AppTypography.fontWeightRegular,
                              ),
                            ),
                          ),
                        ),
                        ...availableParameters.map((param) {
                          final isSelected = selectedParameter?.stationParamId == param.stationParamId;
                          
                          // Format display name: for ambient monitoring type, show "{parameter_name} - {analyser_name}"
                          final displayName = _getParameterDisplayName(param) ?? 'Unknown Parameter';
                          
                          return InkWell(
                            onTap: () {
                              setState(() {
                                selectedParameter = param;
                              });
                              Navigator.pop(context);
                            },
                            child: Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 24.w,
                                vertical: 16.h,
                              ),
                              color: isSelected
                                  ? AppColors.emerald500.withOpacity(0.1)
                                  : Colors.transparent,
                              child: Text(
                                displayName,
                                style: AppTypography.body(
                                  color: isSelected
                                      ? AppColors.emerald400
                                      : AppColors.zinc100,
                                  weight: isSelected
                                      ? AppTypography.fontWeightBold
                                      : AppTypography.fontWeightRegular,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  );
                },
              );
            },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: AppColors.zinc950,
          border: Border.all(
            color: selectedStation == null 
                ? AppColors.zinc700 
                : AppColors.zinc800,
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _getParameterDisplayName(selectedParameter) ?? 'All Parameters',
              style: AppTypography.body(
                color: selectedStation == null
                    ? AppColors.zinc500
                    : AppColors.zinc100,
              ),
            ),
            Icon(
              LucideIcons.chevronDown,
              color: AppColors.zinc500,
              size: 20.sp,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateField(String value, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: AppColors.zinc950,
          border: Border.all(color: AppColors.zinc800),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              value,
              style: AppTypography.body(color: AppColors.zinc100),
            ),
            Icon(
              LucideIcons.calendar,
              color: AppColors.zinc500,
              size: 16.sp,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeIntervalDropdown() {
    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: AppColors.zinc900,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
          ),
          builder: (context) {
            return Container(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: timeIntervals.map((interval) {
                  final isSelected = selectedTimeInterval == interval;
                  return InkWell(
                    onTap: () {
                      setState(() {
                        selectedTimeInterval = interval;
                      });
                      Navigator.pop(context);
                    },
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 24.w,
                        vertical: 16.h,
                      ),
                      color: isSelected
                          ? AppColors.emerald500.withOpacity(0.1)
                          : Colors.transparent,
                      child: Text(
                        interval,
                        style: AppTypography.body(
                          color: isSelected
                              ? AppColors.emerald400
                              : AppColors.zinc100,
                          weight: isSelected
                              ? AppTypography.fontWeightBold
                              : AppTypography.fontWeightRegular,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          },
        );
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: AppColors.zinc950,
          border: Border.all(color: AppColors.zinc800),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              selectedTimeInterval ?? 'Select Interval',
              style: AppTypography.body(color: AppColors.zinc100),
            ),
            Icon(
              LucideIcons.chevronDown,
              color: AppColors.zinc500,
              size: 20.sp,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickRangeButton(String label, bool isSelected) {
    return InkWell(
      onTap: () => _handleQuickRange(label),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.emerald500.withOpacity(0.2)
              : AppColors.zinc950,
          border: Border.all(
            color: isSelected
                ? AppColors.emerald500
                : AppColors.zinc800,
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTypography.body(
            color: isSelected
                ? AppColors.emerald400
                : AppColors.zinc500,
            weight: AppTypography.fontWeightBold,
          ),
        ),
      ),
    );
  }

  Widget _buildPdfItem(DownloadedPdf pdf) {
    final timeAgo = _formatTimeAgo(pdf.downloadedAt);
    
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.zinc900.withOpacity(0.5),
        border: Border.all(
          color: AppColors.zinc800.withOpacity(0.5),
        ),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: InkWell(
              onTap: () => _openPdf(pdf),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: AppColors.rose500.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(
                      LucideIcons.fileText,
                      color: AppColors.rose500,
                      size: 16.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pdf.fileName,
                          style: AppTypography.body(
                            color: AppColors.zinc400,
                            weight: AppTypography.fontWeightBold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          "${pdf.fileSizeFormatted} • $timeAgo",
                          style: AppTypography.caption(
                            color: AppColors.zinc600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: () => _openPdf(pdf),
                icon: Icon(
                  LucideIcons.fileText,
                  color: AppColors.emerald500,
                  size: 20.sp,
                ),
                tooltip: 'Open PDF',
              ),
              IconButton(
                onPressed: () => _sharePdf(pdf),
                icon: Icon(
                  LucideIcons.share2,
                  color: AppColors.zinc400,
                  size: 20.sp,
                ),
                tooltip: 'Share PDF',
              ),
              IconButton(
                onPressed: () => _showDeleteConfirmation(pdf),
                icon: Icon(
                  LucideIcons.trash2,
                  color: AppColors.rose500,
                  size: 20.sp,
                ),
                tooltip: 'Delete PDF',
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
    } else {
      return 'Just now';
    }
  }

  void _showDeleteConfirmation(DownloadedPdf pdf) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.zinc900,
        title: Text(
          'Delete PDF',
          style: AppTypography.title(color: AppColors.zinc100),
        ),
        content: Text(
          'Are you sure you want to delete "${pdf.fileName}"?',
          style: AppTypography.body(color: AppColors.zinc400),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: AppTypography.body(color: AppColors.zinc400),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deletePdf(pdf);
            },
            child: Text(
              'Delete',
              style: AppTypography.body(color: AppColors.rose500),
            ),
          ),
        ],
      ),
    );
  }
}
