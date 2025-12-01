class JwtPayload {
  final String accessToken;
  final List<String> roles;
  final String? userId;
  final String? username;

  JwtPayload({
    required this.accessToken,
    required this.roles,
    this.userId,
    this.username,
  });

  factory JwtPayload.fromJson(Map<String, dynamic> json) {
    return JwtPayload(
      accessToken: json['access_token'] ?? json['accessToken'] ?? '',
      roles: json['roles'] != null 
          ? (json['roles'] is List 
              ? List<String>.from(json['roles'])
              : [json['roles'].toString()])
          : [],
      userId: json['user_id'] ?? json['userId']?.toString(),
      username: json['username']?.toString(),
    );
  }
}


