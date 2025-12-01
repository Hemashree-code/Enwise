class DashRealTimeDetailsModel {
  int? siteId;
  String? siteName;
  List<Stations>? stations;

  DashRealTimeDetailsModel({this.siteId, this.siteName, this.stations});

  DashRealTimeDetailsModel.fromJson(Map<String, dynamic> json) {
    siteId = json['site_id'];
    siteName = json['site_name'];
    if (json['stations'] != null) {
      stations = <Stations>[];
      json['stations'].forEach((v) {
        stations!.add(new Stations.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['site_id'] = this.siteId;
    data['site_name'] = this.siteName;
    if (this.stations != null) {
      data['stations'] = this.stations!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Stations {
  int? id;
  String? stationName;
  bool? isExpired;
  List<MonitoringTypes>? monitoringTypes;

  Stations({this.id, this.stationName, this.isExpired, this.monitoringTypes});

  Stations.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    stationName = json['station_name'];
    isExpired = json['is_expired'];
    if (json['monitoring_types'] != null) {
      monitoringTypes = <MonitoringTypes>[];
      json['monitoring_types'].forEach((v) {
        monitoringTypes!.add(new MonitoringTypes.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['station_name'] = this.stationName;
    data['is_expired'] = this.isExpired;
    if (this.monitoringTypes != null) {
      data['monitoring_types'] =
          this.monitoringTypes!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class MonitoringTypes {
  String? monitoringLabel;
  int? monitoringId;
  List<Parameters>? parameters;

  MonitoringTypes({this.monitoringLabel, this.monitoringId, this.parameters});

  MonitoringTypes.fromJson(Map<String, dynamic> json) {
    monitoringLabel = json['monitoringLabel'];
    monitoringId = json['monitoringId'];
    if (json['parameters'] != null) {
      parameters = <Parameters>[];
      json['parameters'].forEach((v) {
        parameters!.add(new Parameters.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['monitoringLabel'] = this.monitoringLabel;
    data['monitoringId'] = this.monitoringId;
    if (this.parameters != null) {
      data['parameters'] = this.parameters!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Parameters {
  int? id;
  String? parameterName;
  String? analyserName;
  int? stationParamId;
  String? unit;
  bool? isEditable;
  double? d15mAvg;
  String? s15mAvgTime;
  bool? isExpired;

  Parameters(
      {this.id,
      this.parameterName,
      this.analyserName,
      this.stationParamId,
      this.unit,
      this.isEditable,
      this.d15mAvg,
      this.s15mAvgTime,
      this.isExpired});

  Parameters.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    parameterName = json['parameter_name'];
    analyserName = json['analyser_name'];
    stationParamId = json['station_param_id'];
    unit = json['unit'];
    isEditable = json['is_editable'];
    d15mAvg = json['15m_avg'];
    s15mAvgTime = json['15m_avg_time'];
    isExpired = json['is_expired'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['parameter_name'] = this.parameterName;
    data['analyser_name'] = this.analyserName;
    data['station_param_id'] = this.stationParamId;
    data['unit'] = this.unit;
    data['is_editable'] = this.isEditable;
    data['15m_avg'] = this.d15mAvg;
    data['15m_avg_time'] = this.s15mAvgTime;
    data['is_expired'] = this.isExpired;
    return data;
  }
}
