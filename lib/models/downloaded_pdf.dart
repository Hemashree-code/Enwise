import 'package:equatable/equatable.dart';

class DownloadedPdf extends Equatable {
  final String id;
  final String fileName;
  final String filePath;
  final int fileSizeBytes;
  final DateTime downloadedAt;
  final String? reportType;
  final String? stationName;

  const DownloadedPdf({
    required this.id,
    required this.fileName,
    required this.filePath,
    required this.fileSizeBytes,
    required this.downloadedAt,
    this.reportType,
    this.stationName,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fileName': fileName,
      'filePath': filePath,
      'fileSizeBytes': fileSizeBytes,
      'downloadedAt': downloadedAt.toIso8601String(),
      'reportType': reportType,
      'stationName': stationName,
    };
  }

  factory DownloadedPdf.fromJson(Map<String, dynamic> json) {
    return DownloadedPdf(
      id: json['id'] as String,
      fileName: json['fileName'] as String,
      filePath: json['filePath'] as String,
      fileSizeBytes: json['fileSizeBytes'] as int,
      downloadedAt: DateTime.parse(json['downloadedAt'] as String),
      reportType: json['reportType'] as String?,
      stationName: json['stationName'] as String?,
    );
  }

  String get fileSizeFormatted {
    if (fileSizeBytes < 1024) {
      return '$fileSizeBytes B';
    } else if (fileSizeBytes < 1024 * 1024) {
      return '${(fileSizeBytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }

  @override
  List<Object?> get props => [
        id,
        fileName,
        filePath,
        fileSizeBytes,
        downloadedAt,
        reportType,
        stationName,
      ];
}




