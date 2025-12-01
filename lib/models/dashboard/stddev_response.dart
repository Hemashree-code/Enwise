class StdDevResponseModel {
  int? siteId;
  String? siteName;
  String? fromDate;
  String? toDate;
  int? recordsFound;
  List<StdDevData>? data;

  StdDevResponseModel({
    this.siteId,
    this.siteName,
    this.fromDate,
    this.toDate,
    this.recordsFound,
    this.data,
  });

  StdDevResponseModel.fromJson(Map<String, dynamic> json) {
    siteId = json['site_id'];
    siteName = json['site_name'];
    fromDate = json['from_date'];
    toDate = json['to_date'];
    recordsFound = json['records_found'];
    if (json['data'] != null) {
      data = <StdDevData>[];
      for (var item in json['data']) {
        data!.add(StdDevData.fromJson(item));
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['site_id'] = siteId;
    data['site_name'] = siteName;
    data['from_date'] = fromDate;
    data['to_date'] = toDate;
    data['records_found'] = recordsFound;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class StdDevData {
  int? stationId;
  String? stationName;
  int? stationParamId;
  String? parameterName;
  String? unit;
  int? monitoringTypeId;
  String? monitoringTypeName;
  double? stddevToday;

  StdDevData({
    this.stationId,
    this.stationName,
    this.stationParamId,
    this.parameterName,
    this.unit,
    this.monitoringTypeId,
    this.monitoringTypeName,
    this.stddevToday,
  });

  StdDevData.fromJson(Map<String, dynamic> json) {
    // Try both snake_case and camelCase field names
    stationId = json['station_id'] ?? json['stationId'];
    stationName = json['station_name'] ?? json['stationName'];
    stationParamId = json['station_param_id'] ?? json['stationParamId'];
    parameterName = json['parameter_name'] ?? json['parameterName'];
    unit = json['unit'];
    monitoringTypeId = json['monitoring_type_id'] ?? json['monitoringTypeId'];
    monitoringTypeName = json['monitoring_type_name'] ?? json['monitoringTypeName'];
    
    // Handle stddev_today - try both snake_case and camelCase, could be int, double, string, or null
    final stddevTodayRaw = json['stddev_today'] ?? json['stddevToday'] ?? json['stdDevToday'];
    if (stddevTodayRaw != null) {
      if (stddevTodayRaw is double) {
        stddevToday = stddevTodayRaw as double;
      } else if (stddevTodayRaw is int) {
        stddevToday = (stddevTodayRaw as int).toDouble();
      } else if (stddevTodayRaw is String) {
        stddevToday = double.tryParse(stddevTodayRaw as String);
      } else {
        stddevToday = null;
      }
    } else {
      stddevToday = null;
    }
    
    // Debug logging
    print('DEBUG: StdDevData.fromJson - stationId=$stationId, stationParamId=$stationParamId, stddevToday=$stddevToday');
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['station_id'] = stationId;
    data['station_name'] = stationName;
    data['station_param_id'] = stationParamId;
    data['parameter_name'] = parameterName;
    data['unit'] = unit;
    data['monitoring_type_id'] = monitoringTypeId;
    data['monitoring_type_name'] = monitoringTypeName;
    data['stddev_today'] = stddevToday;
    return data;
  }
}

