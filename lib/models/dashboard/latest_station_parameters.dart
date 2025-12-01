class LatestStationParametersModel {
  List<LatestStationParameter>? parameters;

  LatestStationParametersModel({this.parameters});

  LatestStationParametersModel.fromJson(List<dynamic> json) {
    if (json != null) {
      parameters = <LatestStationParameter>[];
      for (var item in json) {
        parameters!.add(LatestStationParameter.fromJson(item));
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (parameters != null) {
      data['parameters'] = parameters!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class LatestStationParameter {
  int? stationParamId;
  String? parameterName;
  double? latestValue;
  String? unit;
  String? timestamp;
  bool? isEditable;
  bool? expired;

  LatestStationParameter({
    this.stationParamId,
    this.parameterName,
    this.latestValue,
    this.unit,
    this.timestamp,
    this.isEditable,
    this.expired,
  });

  LatestStationParameter.fromJson(Map<String, dynamic> json) {
    // Try both snake_case and camelCase field names
    stationParamId = json['station_param_id'] ?? json['stationParamId'];
    parameterName = json['parameter_name'] ?? json['parameterName'];
    
    // Handle latest_value - try both snake_case and camelCase, could be int, double, string, or null
    final latestValueRaw = json['latest_value'] ?? json['latestValue'];
    if (latestValueRaw != null) {
      if (latestValueRaw is double) {
        latestValue = latestValueRaw as double;
      } else if (latestValueRaw is int) {
        latestValue = (latestValueRaw as int).toDouble();
      } else if (latestValueRaw is String) {
        latestValue = double.tryParse(latestValueRaw as String);
      } else {
        latestValue = null;
      }
    } else {
      latestValue = null;
    }
    
    unit = json['unit'];
    timestamp = json['timestamp'];
    isEditable = json['is_editable'] ?? json['isEditable'];
    expired = json['expired'];
    
    // Debug logging
    print('DEBUG: LatestStationParameter.fromJson - stationParamId=$stationParamId, parameterName=$parameterName, latestValue=$latestValue, unit=$unit');
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['station_param_id'] = stationParamId;
    data['latest_value'] = latestValue;
    data['unit'] = unit;
    data['timestamp'] = timestamp;
    data['is_editable'] = isEditable;
    data['expired'] = expired;
    return data;
  }
}

