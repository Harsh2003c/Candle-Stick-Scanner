class GetAppDataResponse {
  List<Scanners>? scanners;
  List<Patterns>? patterns;
  List<TimeFrame>? timeFrames;
  List<BannerAdData>? adSettings;
  AppSettings? appSettings;
  String? ipAddress;
  num? maxAlertLimit;
  List<Ventures>? ventures;

  GetAppDataResponse({
    this.scanners,
    this.patterns,
    this.timeFrames,
    this.appSettings,
    this.adSettings,
    this.ipAddress,
    this.maxAlertLimit,
    this.ventures,
  });

  factory GetAppDataResponse.fromJson(Map<String, dynamic> json) {
    return GetAppDataResponse(
      scanners: json['scanners'] != null
          ? List<Scanners>.from(
          json['scanners'].map((x) => Scanners.fromJson(x)))
          : null,
      patterns: json['patterns'] != null
          ? List<Patterns>.from(
          json['patterns'].map((x) => Patterns.fromJson(x)))
          : null,
      timeFrames: json['time_frame'] != null
          ? List<TimeFrame>.from(
          json['time_frame'].map((x) => TimeFrame.fromJson(x)))
          : null,
      appSettings: json['app_settings'] != null
          ? AppSettings.fromJson(json['app_settings'])
          : null,
      adSettings: json['ads_settings'] != null
          ? List<BannerAdData>.from(
          json['ads_settings'].map((x) => BannerAdData.fromJson(x)))
          : null,
      ventures: json['ventures'] != null
          ? List<Ventures>.from(
          json['ventures'].map((x) => Ventures.fromJson(x)))
          : null,
      ipAddress: json['ip_address'],
      maxAlertLimit: json['max_alert_limit'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (scanners != null) {
      data['scanners'] = scanners!.map((v) => v.toJson()).toList();
    }
    if (patterns != null) {
      data['patterns'] = patterns!.map((v) => v.toJson()).toList();
    }
    if (timeFrames != null) {
      data['time_frame'] = timeFrames!.map((v) => v.toJson()).toList();
    }
    if (appSettings != null) {
      data['app_settings'] = appSettings!.toJson();
    }
    if (adSettings != null) {
      data['ads_settings'] = adSettings!.map((v) => v.toJson()).toList();
    }
    if (ventures != null) {
      data['ventures'] = ventures!.map((v) => v.toJson()).toList();
    }
    data['ip_address'] = ipAddress;
    data['max_alert_limit'] = maxAlertLimit;
    return data;
  }
}

class Ventures {
  String? appName;
  String? appDescription;
  String? androidLink;
  String? iosLink;
  String? icon;

  Ventures(
      {this.appName,
        this.appDescription,
        this.androidLink,
        this.iosLink,
        this.icon});

  Ventures.fromJson(Map<String, dynamic> json) {
    appName = json['appName'];
    appDescription = json['appDescription'];
    androidLink = json['androidLink'];
    iosLink = json['iosLink'];
    icon = json['icon'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['appName'] = appName;
    data['appDescription'] = appDescription;
    data['androidLink'] = androidLink;
    data['iosLink'] = iosLink;
    data['icon'] = icon;
    return data;
  }
}

class Scanners {
  String? scannerId;
  String? scannerName;
  String? shortDescription;
  List<String>? thumbnails;
  List<Description>? description;
  num? orderByNo;
  bool? isEnable;
  bool? isLocked;

  Scanners(
      {this.scannerId,
        this.scannerName,
        this.thumbnails,
        this.orderByNo,
        this.isEnable,
        this.isLocked});

  Scanners.fromJson(Map<String, dynamic> json) {
    scannerId = json['scanner_id'];
    shortDescription = json['short_description'];
    scannerName = json['scanner_name'];
    thumbnails = json['thumbnails'].cast<String>();
    orderByNo = json['order_by_no'];
    isEnable = json['is_enable'];
    isLocked = json['is_locked'];
    if (json['description'] != null) {
      description = <Description>[];
      json['description'].forEach((v) {
        description!.add(Description.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['scanner_id'] = scannerId;
    data['short_description'] = shortDescription;
    data['scanner_name'] = scannerName;
    data['thumbnails'] = thumbnails;
    data['order_by_no'] = orderByNo;
    data['is_enable'] = isEnable;
    data['is_locked'] = isLocked;
    if (description != null) {
      data['description'] = description!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Description {
  String? title;
  List<String>? details;

  Description({this.title, this.details});

  Description.fromJson(Map<String, dynamic> json) {
    title = json['title'];
    details = json['details'].cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['title'] = title;
    data['details'] = details;
    return data;
  }
}

class Patterns {
  String? patternId;
  int? pId;
  String? patternName;
  String? patternType;
  List<String>? thumbnails;
  String? shortDescription;
  List<Description>? howToUseDescription;
  String? patternIcon;
  bool? isEnable;
  bool? isLocked;

  Patterns(
      {this.patternId,
        this.pId,
        this.patternName,
        this.patternType,
        this.thumbnails,
        this.shortDescription,
        this.howToUseDescription,
        this.patternIcon,
        this.isEnable,
        this.isLocked});

  Patterns.fromJson(Map<String, dynamic> json) {
    patternId = json['pattern_id'];
    pId = json['pId'];
    patternName = json['pattern_name'];
    patternType = json['pattern_type'];
    thumbnails = json['thumbnails'].cast<String>();
    shortDescription = json['short_description'];
    // howToUseDescription = json['how_to_use_description'];
    if (json['how_to_use_description'] != null) {
      howToUseDescription = <Description>[];
      json['how_to_use_description'].forEach((v) {
        howToUseDescription!.add(Description.fromJson(v));
      });
    }
    patternIcon = json['pattern_icon'];
    isEnable = json['is_enable'];
    isLocked = json['is_locked'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['pattern_id'] = patternId;
    data['pId'] = pId;
    data['pattern_name'] = patternName;
    data['pattern_type'] = patternType;
    data['thumbnails'] = thumbnails;
    data['short_description'] = shortDescription;
    if (howToUseDescription != null) {
      data['how_to_use_description'] = howToUseDescription!.map((v) => v.toJson()).toList();
    }
    data['pattern_icon'] = patternIcon;
    data['is_enable'] = isEnable;
    data['is_locked'] = isLocked;
    return data;
  }
}

class TimeFrame {
  String? id;
  String? timeFrame;
  int? minutes;
  int? orderByNo;
  bool? isEnable;
  bool? isLocked;

  TimeFrame(
      {this.id,
        this.timeFrame,
        this.minutes,
        this.orderByNo,
        this.isEnable,
        this.isLocked});

  TimeFrame.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    timeFrame = json['time_frame'];
    minutes = json['minutes'];
    orderByNo = json['order_by_no'];
    isEnable = json['is_enable'];
    isLocked = json['is_locked'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['time_frame'] = timeFrame;
    data['minutes'] = minutes;
    data['order_by_no'] = orderByNo;
    data['is_enable'] = isEnable;
    data['is_locked'] = isLocked;
    return data;
  }
}

class BannerAdData {
  String? adId;
  String? adLocation;
  String? adType;
  String? platform;
  String? adUnitId;
  String? iosAdUnitId;
  bool? isActive;
  int? priority;
  int? refreshInterval;

  BannerAdData({
    this.adId,
    this.adLocation,
    this.adType,
    this.platform,
    this.adUnitId,
    this.iosAdUnitId,
    this.isActive,
    this.priority,
    this.refreshInterval,
  });

  BannerAdData.fromJson(Map<String, dynamic> json) {
    adId = json['ad_id'];
    adLocation = json['ad_location'];
    adType = json['ad_type'];
    platform = json['platform'];
    adUnitId = json['ad_unit_id'];
    iosAdUnitId = json['ios_ad_unit_id'];
    isActive = json['is_active'];
    priority = json['priority'];
    refreshInterval = json['refresh_interval'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['ad_location'] = adLocation;
    data['ad_type'] = adType;
    data['platform'] = platform;
    data['ad_unit_id'] = adUnitId;
    data['ios_ad_unit_id'] = iosAdUnitId;
    data['is_active'] = isActive;
    data['priority'] = priority;
    data['refresh_interval'] = refreshInterval;
    return data;
  }
}

class AppSettings {
  String? id;
  num? androidAppVersion;
  num? iosAppVersion;
  bool? isForceUpdate;
  String? androidLiveUrl;
  String? iosLiveUrl;
  String? privacyLink;
  String? termsLink;
  String? aboutUsLink;
  String? contactUsEmail;
  String? supportEmail;
  String? shareAppText;

  AppSettings(
      {this.id,
        this.androidAppVersion,
        this.iosAppVersion,
        this.isForceUpdate,
        this.androidLiveUrl,
        this.iosLiveUrl,
        this.privacyLink,
        this.termsLink,
        this.aboutUsLink,
        this.contactUsEmail,
        this.supportEmail,
        this.shareAppText});

  AppSettings.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    androidAppVersion = json['android_app_version'] as num;
    iosAppVersion = json['ios_app_version'];
    isForceUpdate = json['is_force_update'];
    androidLiveUrl = json['android_live_url'];
    iosLiveUrl = json['ios_live_url'];
    privacyLink = json['privacy_link'];
    termsLink = json['terms_link'];
    aboutUsLink = json['about_us_link'];
    contactUsEmail = json['contact_us_email'];
    supportEmail = json['support_email'];
    shareAppText = json['share_app_text'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['android_app_version'] = androidAppVersion;
    data['ios_app_version'] = iosAppVersion;
    data['is_force_update'] = isForceUpdate;
    data['android_live_url'] = androidLiveUrl;
    data['ios_live_url'] = iosLiveUrl;
    data['privacy_link'] = privacyLink;
    data['terms_link'] = termsLink;
    data['about_us_link'] = aboutUsLink;
    data['contact_us_email'] = contactUsEmail;
    data['support_email'] = supportEmail;
    data['share_app_text'] = shareAppText;
    return data;
  }
}

class PackageInfoModel {
  String? appName;
  String? packageName;
  String? version;
  String? buildNumber;

  PackageInfoModel({this.appName, this.packageName, this.version, this.buildNumber});

  PackageInfoModel.fromJson(Map<String, dynamic> json) {
    appName = json['appName'];
    packageName = json['packageName'];
    version = json['version'];
    buildNumber = json['buildNumber'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['appName'] = appName;
    data['packageName'] = packageName;
    data['version'] = version;
    data['buildNumber'] = buildNumber;
    return data;
  }
}

class SignUpReq {
  String? fullName;
  String? email;
  String? mobileCode;
  String? mobileNumber;
  String? fcmToken;
  String? deviceId;
  String? ipAddress;
  String? deviceOs;
  String? appVersion;
  String? provider;
  String? providerToken;

  SignUpReq({
    this.fullName,
        this.email,
        this.mobileCode,
        this.mobileNumber,
        this.fcmToken,
        this.deviceId,
        this.ipAddress,
        this.deviceOs,
        this.appVersion,
        this.provider,
        this.providerToken,
  });

  SignUpReq.fromJson(Map<String, dynamic> json) {
    fullName = json['full_name'];
    email = json['email'];
    mobileCode = json['mobile_code'];
    mobileNumber = json['mobile_number'];
    fcmToken = json['fcm_token'];
    deviceId = json['device_id'];
    ipAddress = json['ip_address'];
    deviceOs = json['device_os'];
    appVersion = json['app_version'];
    provider = json['provider'];
    providerToken = json['provider_token'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['full_name'] = fullName;
    data['email'] = email;
    data['mobile_code'] = mobileCode;
    data['mobile_number'] = mobileNumber;
    data['fcm_token'] = fcmToken;
    data['device_id'] = deviceId;
    data['ip_address'] = ipAddress;
    data['device_os'] = deviceOs;
    data['app_version'] = appVersion;
    data['provider'] = provider;
    data['provider_token'] = providerToken;
    return data;
  }
}

class SignInReq {
  String? loginId;
  String? deviceId;
  String? fcmToken;
  String? ipAddress;
  String? deviceOs;
  String? appVersion;

  SignInReq(
      {this.loginId,
        this.deviceId,
        this.fcmToken,
        this.ipAddress,
        this.deviceOs,
        this.appVersion});

  SignInReq.fromJson(Map<String, dynamic> json) {
    loginId = json['login_id'];
    deviceId = json['device_id'];
    fcmToken = json['fcm_token'];
    ipAddress = json['ip_address'];
    deviceOs = json['device_os'];
    appVersion = json['app_version'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['login_id'] = loginId;
    data['device_id'] = deviceId;
    data['fcm_token'] = fcmToken;
    data['ip_address'] = ipAddress;
    data['device_os'] = deviceOs;
    data['app_version'] = appVersion;
    return data;
  }
}

class SignUpData {
  String? userId;
  String? jwtToken;
  String? fullName;
  String? email;
  String? mobileNumber;
  String? mobileCode;
  bool? isGuest;
  bool? isEmailVerified;
  bool? isMobileVerified;

  SignUpData(
      {this.userId,
        this.jwtToken,
        this.fullName,
        this.email,
        this.mobileNumber,
        this.mobileCode,
        this.isGuest,
        this.isEmailVerified,
        this.isMobileVerified});

  SignUpData.fromJson(Map<String, dynamic> json) {
    userId = json['user_id'];
    jwtToken = json['jwt_token'];
    fullName = json['full_name'];
    email = json['email'];
    mobileNumber = json['mobile_number'];
    mobileCode = json['mobile_code'];
    isGuest = json['is_guest'];
    isEmailVerified = json['is_email_verified'];
    isMobileVerified = json['is_mobile_verified'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['user_id'] = userId;
    data['jwt_token'] = jwtToken;
    data['full_name'] = fullName;
    data['email'] = email;
    data['mobile_number'] = mobileNumber;
    data['mobile_code'] = mobileCode;
    data['is_guest'] = isGuest;
    data['is_email_verified'] = isEmailVerified;
    data['is_mobile_verified'] = isMobileVerified;
    return data;
  }
}

class SendOtpResponse {
  int? allowedAttempts;
  int? validDurationMinutes;

  SendOtpResponse({this.allowedAttempts, this.validDurationMinutes});

  SendOtpResponse.fromJson(Map<String, dynamic> json) {
    allowedAttempts = json['allowed_attempts'];
    validDurationMinutes = json['valid_duration_minutes'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['allowed_attempts'] = allowedAttempts;
    data['valid_duration_minutes'] = validDurationMinutes;
    return data;
  }
}

class RegenerateTokenReq {
  String? token;
  String? ipAddress;
  String? deviceOs;
  String? deviceId;

  RegenerateTokenReq({
    this.token,
    this.ipAddress,
    this.deviceOs,
    this.deviceId,
  });

  RegenerateTokenReq.fromJson(Map<String, dynamic> json) {
    token = json['token'];
    ipAddress = json['ip_address'];
    deviceOs = json['device_os'];
    deviceId = json['device_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['token'] = token;
    data['ip_address'] = ipAddress;
    data['device_os'] = deviceOs;
    data['device_id'] = deviceId;
    return data;
  }
}

class RegenerateTokenResponse {
  String? jwtToken;

  RegenerateTokenResponse({this.jwtToken});

  RegenerateTokenResponse.fromJson(Map<String, dynamic> json) {
    jwtToken = json['jwt_token'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['jwt_token'] = jwtToken;
    return data;
  }
}

class EditProfileReq {
  String? userId;
  String? userName;
  String? email;
  String? mobileCode;
  String? mobileNumber;

  EditProfileReq(
      {this.userId,
        this.userName,
        this.email,
        this.mobileCode,
        this.mobileNumber});

  EditProfileReq.fromJson(Map<String, dynamic> json) {
    userId = json['user_id'];
    userName = json['user_name'];
    email = json['email'];
    mobileCode = json['mobile_code'];
    mobileNumber = json['mobile_number'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['user_id'] = userId;
    data['user_name'] = userName;
    data['email'] = email;
    data['mobile_code'] = mobileCode;
    data['mobile_number'] = mobileNumber;
    return data;
  }
}

class SubscriptionPlanDataResponse {
  String? subscriptionPlanId;
  String? productId;
  String? planName;
  String? shortDescription;
  List<String>? description;
  num? price;
  String? currency;
  num? duration;

  SubscriptionPlanDataResponse(
      {this.subscriptionPlanId,
        this.productId,
        this.planName,
        this.shortDescription,
        this.description,
        this.price,
        this.currency,
        this.duration});

  SubscriptionPlanDataResponse.fromJson(Map<String, dynamic> json) {
    subscriptionPlanId = json['subscription_plan_id'];
    productId = json['product_id'];
    planName = json['plan_name'];
    shortDescription = json['short_description'];
    description = json['description'].cast<String>();
    price = json['price'];
    currency = json['currency'];
    duration = json['duration'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['subscription_plan_id'] = subscriptionPlanId;
    data['product_id'] = productId;
    data['plan_name'] = planName;
    data['short_description'] = shortDescription;
    data['description'] = description;
    data['price'] = price;
    data['currency'] = currency;
    data['duration'] = duration;
    return data;
  }
}



