class StdDev7DaysResponseModel {
  int? siteId;
  String? siteName;
  int? stationId;
  String? stationName;
  int? stationParamId;
  String? parameterName;
  String? unit;
  String? fromDate;
  String? toDate;
  int? recordsFound;
  List<StdDev7DaysData>? data;

  StdDev7DaysResponseModel({
    this.siteId,
    this.siteName,
    this.stationId,
    this.stationName,
    this.stationParamId,
    this.parameterName,
    this.unit,
    this.fromDate,
    this.toDate,
    this.recordsFound,
    this.data,
  });

  StdDev7DaysResponseModel.fromJson(Map<String, dynamic> json) {
    siteId = json['site_id'];
    siteName = json['site_name'];
    stationId = json['station_id'];
    stationName = json['station_name'];
    stationParamId = json['station_param_id'];
    parameterName = json['parameter_name'];
    unit = json['unit'];
    fromDate = json['from_date'];
    toDate = json['to_date'];
    recordsFound = json['records_found'];
    if (json['data'] != null) {
      data = <StdDev7DaysData>[];
      for (var item in json['data']) {
        data!.add(StdDev7DaysData.fromJson(item));
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['site_id'] = siteId;
    data['site_name'] = siteName;
    data['station_id'] = stationId;
    data['station_name'] = stationName;
    data['station_param_id'] = stationParamId;
    data['parameter_name'] = parameterName;
    data['unit'] = unit;
    data['from_date'] = fromDate;
    data['to_date'] = toDate;
    data['records_found'] = recordsFound;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class StdDev7DaysData {
  String? date;
  double? stddevValue;

  StdDev7DaysData({
    this.date,
    this.stddevValue,
  });

  StdDev7DaysData.fromJson(Map<String, dynamic> json) {
    date = json['date'];
    stddevValue = json['stddev_value']?.toDouble();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['date'] = date;
    data['stddev_value'] = stddevValue;
    return data;
  }
}

