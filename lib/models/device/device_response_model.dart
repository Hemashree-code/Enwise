class DeviceResponseModel {
  final int deviceId;
  final String deviceUid;
  final String deviceName;
  final double? latitude;
  final double? longitude;
  final String deviceType;
  final String createdAt;
  final String updatedAt;
  final String chipId;
  final String status; // "Online", "Offline", etc.
  final String lastPing; // ISO 8601 datetime string
  final String deviceAuthkey;
  final String siteName;

  DeviceResponseModel({
    required this.deviceId,
    required this.deviceUid,
    required this.deviceName,
    this.latitude,
    this.longitude,
    required this.deviceType,
    required this.createdAt,
    required this.updatedAt,
    required this.chipId,
    required this.status,
    required this.lastPing,
    required this.deviceAuthkey,
    required this.siteName,
  });

  factory DeviceResponseModel.fromJson(Map<String, dynamic> json) {
    return DeviceResponseModel(
      deviceId: json['device_id'] as int,
      deviceUid: json['device_uid'] as String,
      deviceName: json['device_name'] as String,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      deviceType: json['device_type'] as String,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
      chipId: json['chip_id'] as String,
      status: json['status'] as String,
      lastPing: json['last_ping'] as String,
      deviceAuthkey: json['device_authkey'] as String,
      siteName: json['site_name'] as String,
    );
  }
}

class DevicesListResponseModel {
  final int statusCode;
  final String detail;
  final List<DeviceResponseModel> devices;

  DevicesListResponseModel({
    required this.statusCode,
    required this.detail,
    required this.devices,
  });

  factory DevicesListResponseModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> dataList = json['data'] as List<dynamic>;
    return DevicesListResponseModel(
      statusCode: json['status_code'] as int,
      detail: (json['detail'] as List<dynamic>).first['message'] as String,
      devices: dataList.map((item) => DeviceResponseModel.fromJson(item as Map<String, dynamic>)).toList(),
    );
  }
}




