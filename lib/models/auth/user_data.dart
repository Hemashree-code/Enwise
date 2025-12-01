class UserData {
  final String accessToken;
  final List<String> roles;
  final int siteId;
  final String? userId;
  final String? username;

  UserData({
    required this.accessToken,
    required this.roles,
    required this.siteId,
    this.userId,
    this.username,
  });

  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'roles': roles,
      'siteId': siteId,
      'userId': userId,
      'username': username,
    };
  }

  factory UserData.fromJson(Map<String, dynamic> json) {
    // Handle siteId as int - convert from int or string
    int siteIdValue = 0;
    if (json['siteId'] != null) {
      if (json['siteId'] is int) {
        siteIdValue = json['siteId'] as int;
      } else if (json['siteId'] is String) {
        siteIdValue = int.tryParse(json['siteId'] as String) ?? 0;
      }
    }

    return UserData(
      accessToken: json['accessToken'] ?? '',
      roles: json['roles'] != null 
          ? (json['roles'] is List 
              ? List<String>.from(json['roles'])
              : [json['roles'].toString()])
          : [],
      siteId: siteIdValue,
      userId: json['userId']?.toString(),
      username: json['username']?.toString(),
    );
  }
}


