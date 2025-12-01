class SiteAlertsModel {
  final List<ExceedanceAlert> exceedanceAlerts;
  final List<DeviceOfflineAlert> deviceOffline;

  SiteAlertsModel({
    required this.exceedanceAlerts,
    required this.deviceOffline,
  });

  factory SiteAlertsModel.fromJson(Map<String, dynamic> json) {
    return SiteAlertsModel(
      exceedanceAlerts: (json['exceedance_alerts'] as List<dynamic>?)
              ?.map((item) => ExceedanceAlert.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      deviceOffline: (json['device_offline'] as List<dynamic>?)
              ?.map((item) => DeviceOfflineAlert.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'exceedance_alerts': exceedanceAlerts.map((alert) => alert.toJson()).toList(),
      'device_offline': deviceOffline.map((device) => device.toJson()).toList(),
    };
  }
}

class ExceedanceAlert {
  final String stationName;
  final String parameterName;
  final double exceedanceValue;
  final DateTime exceedanceTime;
  final bool mailDelivered;
  final DateTime? deliveredTime;
  final String? mailStatus;
  final DateTime? bucketStart;

  ExceedanceAlert({
    required this.stationName,
    required this.parameterName,
    required this.exceedanceValue,
    required this.exceedanceTime,
    required this.mailDelivered,
    this.deliveredTime,
    this.mailStatus,
    this.bucketStart,
  });

  factory ExceedanceAlert.fromJson(Map<String, dynamic> json) {
    return ExceedanceAlert(
      stationName: json['station_name'] ?? '',
      parameterName: json['parameter_name'] ?? '',
      exceedanceValue: (json['exceedance_value'] as num?)?.toDouble() ?? 0.0,
      exceedanceTime: json['exceedance_time'] != null
          ? DateTime.parse(json['exceedance_time'] as String)
          : DateTime.now(),
      mailDelivered: json['mail_delivered'] ?? false,
      deliveredTime: json['delivered_time'] != null
          ? DateTime.parse(json['delivered_time'] as String)
          : null,
      mailStatus: json['mail_status'] as String?,
      bucketStart: json['bucket_start'] != null
          ? DateTime.parse(json['bucket_start'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'station_name': stationName,
      'parameter_name': parameterName,
      'exceedance_value': exceedanceValue,
      'exceedance_time': exceedanceTime.toIso8601String(),
      'mail_delivered': mailDelivered,
      'delivered_time': deliveredTime?.toIso8601String(),
      'mail_status': mailStatus,
      'bucket_start': bucketStart?.toIso8601String(),
    };
  }
}

class DeviceOfflineAlert {
  final String stationName;
  final String deviceName;
  final String deviceUid;
  final DateTime lastPing;
  final int minutesSinceLastPing;
  final bool isOffline;
  final String? status;
  final String? deviceStatus;

  DeviceOfflineAlert({
    required this.stationName,
    required this.deviceName,
    required this.deviceUid,
    required this.lastPing,
    required this.minutesSinceLastPing,
    required this.isOffline,
    this.status,
    this.deviceStatus,
  });

  factory DeviceOfflineAlert.fromJson(Map<String, dynamic> json) {
    return DeviceOfflineAlert(
      stationName: json['station_name'] ?? '',
      deviceName: json['device_name'] ?? '',
      deviceUid: json['device_uid'] ?? '',
      lastPing: json['last_ping'] != null
          ? DateTime.parse(json['last_ping'] as String)
          : DateTime.now(),
      minutesSinceLastPing: json['minutes_since_last_ping'] ?? 0,
      isOffline: json['is_offline'] ?? false,
      status: json['status'] as String?,
      deviceStatus: json['device_status'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'station_name': stationName,
      'device_name': deviceName,
      'device_uid': deviceUid,
      'last_ping': lastPing.toIso8601String(),
      'minutes_since_last_ping': minutesSinceLastPing,
      'is_offline': isOffline,
      'status': status,
      'device_status': deviceStatus,
    };
  }
}


