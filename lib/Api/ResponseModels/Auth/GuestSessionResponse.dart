class GuestLoginReq {
  String? fcmToken;
  String? deviceId;
  String? ipAddress;
  String? deviceOs;
  String? appVersion;

  GuestLoginReq(
      {this.fcmToken,
        this.deviceId,
        this.ipAddress,
        this.deviceOs,
        this.appVersion});

  GuestLoginReq.fromJson(Map<String, dynamic> json) {
    fcmToken = json['fcm_token'];
    deviceId = json['device_id'];
    ipAddress = json['ip_address'];
    deviceOs = json['device_os'];
    appVersion = json['app_version'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['fcm_token'] = fcmToken;
    data['device_id'] = deviceId;
    data['ip_address'] = ipAddress;
    data['device_os'] = deviceOs;
    data['app_version'] = appVersion;
    return data;
  }
}


class GuestSessionResponse {
  String? userId;
  String? jwtToken;
  bool? isGuest;

  GuestSessionResponse({
    this.userId,
    this.jwtToken,
    this.isGuest,
  });

  factory GuestSessionResponse.fromJson(Map<String, dynamic> json) {
    return GuestSessionResponse(
      userId: json['user_id'] ?? '',
      jwtToken: json['jwt_token'] ?? '',
      isGuest: json['is_guest'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'jwt_token': jwtToken,
      'is_guest': isGuest,
    };
  }
}

class MobileCodeResponse {
  String? countryCode;
  String? mobileCode;

  MobileCodeResponse({this.countryCode, this.mobileCode});

  MobileCodeResponse.fromJson(Map<String, dynamic> json) {
    countryCode = json['country_code'];
    mobileCode = json['mobile_code'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['country_code'] = countryCode;
    data['mobile_code'] = mobileCode;
    return data;
  }
}
