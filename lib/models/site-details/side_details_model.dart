class SiteDetailsModel {
  final int? siteId;
  final String? siteUID;
  final String siteName;
  final String? address;
  final String city;
  final String state;
  final double? latitude;
  final double? longitude;
  final String? authKey;
  final String authExpiry;
  final String groupName;
  final int totalMonitoringStations;
  final int totalParametersCount;
  final int pcbParameterCount;
  final double dataAvailablity;
  final int deviceAvailablity;
  final String? lastFetchedTime;
  final String? availabilityDate;
  final int totalExceedingParameters;

  SiteDetailsModel({
    this.siteId,
    this.siteUID,
    required this.siteName,
    this.address,
    required this.city,
    required this.state,
    this.latitude,
    this.longitude,
    this.authKey,
    required this.authExpiry,
    required this.groupName,
    required this.totalMonitoringStations,
    required this.totalParametersCount,
    required this.pcbParameterCount,
    required this.dataAvailablity,
    required this.deviceAvailablity,
    this.lastFetchedTime,
    this.availabilityDate,
    required this.totalExceedingParameters,
  });

  factory SiteDetailsModel.fromJson(Map<String, dynamic> json) {
    return SiteDetailsModel(
      siteId: json['siteId'] as int?,
      siteUID: json['siteUID'] as String?,
      siteName: json['siteName'] as String? ?? '',
      address: json['address'] as String?,
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      authKey: json['authKey'] as String?,
      authExpiry: json['authExpiry'] as String? ?? '',
      groupName: json['groupName'] as String? ?? '',
      totalMonitoringStations: json['totalMonitoringStations'] as int? ?? 0,
      totalParametersCount: json['totalParametersCount'] as int? ?? 0,
      pcbParameterCount: json['pcb_parameter_ct'] as int? ?? 0,
      dataAvailablity: (json['dataAvailablity'] as num?)?.toDouble() ?? 0.0,
      deviceAvailablity: json['deviceAvailablity'] as int? ?? 0,
      lastFetchedTime: json['lastfetchedTime'] as String?,
      availabilityDate: json['availabilityDate'] as String?,
      totalExceedingParameters: json['totalExceedingParameters'] as int? ?? 0,
    );
  }
}