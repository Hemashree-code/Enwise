import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:flutter/services.dart';
import '../models/downloaded_pdf.dart';
import 'local_storage.dart';
import 'dart:convert';

class PdfStorageService {
  static Directory? _pdfDirectory;
  static const MethodChannel _channel = MethodChannel('com.example.enwise/file_helper');
  
  // Open file using native method (works better with content URIs)
  static Future<bool> openFile(String filePath, String? mimeType) async {
    if (!Platform.isAndroid) {
      return false;
    }
    
    try {
      final result = await _channel.invokeMethod<bool>('openFile', {
        'filePath': filePath,
        'mimeType': mimeType,
      });
      return result ?? false;
    } catch (e) {
      print('DEBUG: PdfStorageService - Error opening file via native method: $e');
      return false;
    }
  }

  // Initialize PDF directory - use Downloads folder for Android
  static Future<void> init() async {
    try {
      if (Platform.isAndroid) {
        // For Android, try multiple approaches to get Downloads folder
        Directory? downloadsDir;
        
        // Method 1: Try to get Downloads directory directly
        try {
          // Get external storage directory
          final externalDir = await getExternalStorageDirectory();
          if (externalDir != null) {
            // Extract base path: /storage/emulated/0
            final basePath = externalDir.path.split('/Android')[0];
            
            // Try different Downloads folder paths
            final possiblePaths = [
              path.join(basePath, 'Download'),           // Standard Downloads
              path.join(basePath, 'Downloads'),        // Alternative spelling
              '/storage/emulated/0/Download',           // Direct path
              '/sdcard/Download',                       // SD card path
            ];
            
            for (final downloadPath in possiblePaths) {
              try {
                final dir = Directory(downloadPath);
                if (await dir.exists() || await _tryCreateDirectory(dir)) {
                  // Create Enwise subdirectory
                  final enwiseDir = Directory(path.join(downloadPath, 'Enwise'));
                  if (await _tryCreateDirectory(enwiseDir)) {
                    // Test write access
                    final testFile = File(path.join(enwiseDir.path, '.test_write'));
                    try {
                      await testFile.writeAsString('test');
                      await testFile.delete();
                      downloadsDir = enwiseDir;
                      print('DEBUG: PdfStorageService - Successfully using Downloads: ${downloadsDir.path}');
                      break;
                    } catch (e) {
                      print('DEBUG: PdfStorageService - Cannot write to $downloadPath: $e');
                    }
                  }
                }
              } catch (e) {
                print('DEBUG: PdfStorageService - Error with path $downloadPath: $e');
              }
            }
          }
        } catch (e) {
          print('DEBUG: PdfStorageService - Error accessing Downloads: $e');
        }
        
        // If Downloads worked, use it
        if (downloadsDir != null) {
          _pdfDirectory = downloadsDir;
          return;
        }
        
        // Fallback: Use external storage directory (accessible via file manager)
        try {
          final externalDir = await getExternalStorageDirectory();
          if (externalDir != null) {
            _pdfDirectory = Directory(path.join(externalDir.path, 'Enwise'));
            if (!await _pdfDirectory!.exists()) {
              await _pdfDirectory!.create(recursive: true);
            }
            print('DEBUG: PdfStorageService - Using external storage: ${_pdfDirectory!.path}');
            print('DEBUG: PdfStorageService - Files will be in: Android/data/com.example.enwise/files/Enwise');
            return;
          }
        } catch (e) {
          print('DEBUG: PdfStorageService - Error with external storage: $e');
        }
      } else if (Platform.isIOS) {
        // For iOS, use app documents directory
        final appDir = await getApplicationDocumentsDirectory();
        _pdfDirectory = Directory(path.join(appDir.path, 'Enwise'));
        if (!await _pdfDirectory!.exists()) {
          await _pdfDirectory!.create(recursive: true);
        }
        print('DEBUG: PdfStorageService - Using iOS documents directory: ${_pdfDirectory!.path}');
        return;
      }
      
      // Final fallback to app documents directory
      final appDir = await getApplicationDocumentsDirectory();
      _pdfDirectory = Directory(path.join(appDir.path, 'enwise_pdfs'));
      if (!await _pdfDirectory!.exists()) {
        await _pdfDirectory!.create(recursive: true);
      }
      print('DEBUG: PdfStorageService - Using app documents directory: ${_pdfDirectory!.path}');
    } catch (e) {
      print('DEBUG: PdfStorageService - Error initializing directory: $e');
    }
  }
  
  // Helper method to try creating a directory
  static Future<bool> _tryCreateDirectory(Directory dir) async {
    try {
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      return await dir.exists();
    } catch (e) {
      return false;
    }
  }

  // Get all downloaded PDFs
  static List<DownloadedPdf> getAllPdfs() {
    try {
      final pdfsData = LocalStorage.get(StorageKey.downloadedPdfs);
      if (pdfsData == null) return [];

      if (pdfsData is String) {
        final List<dynamic> jsonList = jsonDecode(pdfsData);
        return jsonList.map((json) => DownloadedPdf.fromJson(json as Map<String, dynamic>)).toList()
          ..sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt)); // Sort by newest first
      } else if (pdfsData is List) {
        return pdfsData.map((json) => DownloadedPdf.fromJson(json as Map<String, dynamic>)).toList()
          ..sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));
      }
      return [];
    } catch (e) {
      print('DEBUG: PdfStorageService - Error getting PDFs: $e');
      return [];
    }
  }

  // Save PDF metadata
  static Future<void> _savePdfList(List<DownloadedPdf> pdfs) async {
    try {
      final jsonList = pdfs.map((pdf) => pdf.toJson()).toList();
      LocalStorage.put(StorageKey.downloadedPdfs, jsonEncode(jsonList));
    } catch (e) {
      print('DEBUG: PdfStorageService - Error saving PDF list: $e');
    }
  }

  // Add a downloaded PDF
  static Future<String?> savePdf({
    required List<int> pdfBytes,
    required String fileName,
    String? reportType,
    String? stationName,
  }) async {
    try {
      if (_pdfDirectory == null) {
        await init();
      }
      if (_pdfDirectory == null) {
        throw Exception('PDF directory not initialized');
      }

      // Generate unique ID
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      // Preserve file extension (e.g., .pdf, .csv.gz) while sanitizing the rest
      final extension = path.extension(fileName);
      final nameWithoutExt = path.basenameWithoutExtension(fileName);
      final safeName = nameWithoutExt.replaceAll(RegExp(r'[^\w\s-]'), '_');
      final safeFileName = '$safeName$extension';
      // Use just the filename (without ID prefix) for better visibility in file manager
      final filePath = path.join(_pdfDirectory!.path, safeFileName);

      // For Android, use native method to save to Downloads (visible in file manager)
      String finalFilePath = filePath;
      bool isContentUri = false;
      int fileSize = pdfBytes.length; // Use bytes length as default
      
      if (Platform.isAndroid) {
        try {
          final result = await _channel.invokeMethod<String>('saveFileToDownloads', {
            'fileName': safeFileName,
            'bytes': pdfBytes,
          });
          if (result != null && result.isNotEmpty) {
            finalFilePath = result;
            isContentUri = result.startsWith('content://');
            print('DEBUG: PdfStorageService - File saved to Downloads via native method: $finalFilePath');
            print('DEBUG: PdfStorageService - Is content URI: $isContentUri');
            // For content URIs, we already have the file size from pdfBytes
            fileSize = pdfBytes.length;
          } else {
            print('DEBUG: PdfStorageService - Native method returned null, using fallback');
            // Fallback to regular file write
            final file = File(filePath);
            await file.writeAsBytes(pdfBytes);
            finalFilePath = filePath;
            fileSize = await file.length();
          }
        } catch (e) {
          print('DEBUG: PdfStorageService - Error using native method: $e');
          print('DEBUG: PdfStorageService - Falling back to regular file write');
          // Fallback to regular file write
          final file = File(filePath);
          await file.writeAsBytes(pdfBytes);
          finalFilePath = filePath;
          fileSize = await file.length();
        }
      } else {
        // For iOS and other platforms, use regular file write
        final file = File(filePath);
        await file.writeAsBytes(pdfBytes);
        finalFilePath = filePath;
        fileSize = await file.length();
      }

      // Only try to get file size from File if it's not a content URI
      if (!isContentUri) {
        try {
          final file = File(finalFilePath);
          if (await file.exists()) {
            fileSize = await file.length();
          }
        } catch (e) {
          print('DEBUG: PdfStorageService - Could not get file size from File, using bytes length: $e');
          // fileSize already set to pdfBytes.length above
        }
      }

      // Create PDF metadata
      final pdf = DownloadedPdf(
        id: id,
        fileName: safeFileName,
        filePath: finalFilePath,
        fileSizeBytes: fileSize,
        downloadedAt: DateTime.now(),
        reportType: reportType,
        stationName: stationName,
      );

      // Add to list
      final pdfs = getAllPdfs();
      pdfs.insert(0, pdf); // Add to beginning
      await _savePdfList(pdfs);

      print('DEBUG: PdfStorageService - File saved successfully');
      print('DEBUG: PdfStorageService - File path: $finalFilePath');
      print('DEBUG: PdfStorageService - File size: $fileSize bytes');
      print('DEBUG: PdfStorageService - File name: $safeFileName');
      return finalFilePath;
    } catch (e) {
      print('DEBUG: PdfStorageService - Error saving PDF: $e');
      return null;
    }
  }

  // Delete a PDF
  static Future<bool> deletePdf(String id) async {
    try {
      final pdfs = getAllPdfs();
      final pdf = pdfs.firstWhere((p) => p.id == id);
      
      // Delete file
      final file = File(pdf.filePath);
      if (await file.exists()) {
        await file.delete();
      }

      // Remove from list
      pdfs.removeWhere((p) => p.id == id);
      await _savePdfList(pdfs);

      return true;
    } catch (e) {
      print('DEBUG: PdfStorageService - Error deleting PDF: $e');
      return false;
    }
  }

  // Get PDF file
  static File? getPdfFile(String filePath) {
    try {
      final file = File(filePath);
      if (file.existsSync()) {
        return file;
      }
      return null;
    } catch (e) {
      print('DEBUG: PdfStorageService - Error getting PDF file: $e');
      return null;
    }
  }
  
}


