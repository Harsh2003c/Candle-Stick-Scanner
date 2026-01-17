class NotificationDataResponse {
  String? id;
  String? instrumentExchange;
  String? instrumentId;
  String? instrumentName;
  String? scannerName;
  String? patternName;
  String? timeFrame;
  bool? isHighBreakout;
  bool? isLowBreakout;
  bool? isEnable;
  String? entryDateTime;
  num? highPrice;
  num? lowPrice;

  NotificationDataResponse(
      {this.id,
        this.instrumentExchange,
        this.instrumentId,
        this.instrumentName,
        this.scannerName,
        this.patternName,
        this.timeFrame,
        this.isHighBreakout,
        this.isLowBreakout,
        this.isEnable,
        this.entryDateTime,
        this.highPrice,
        this.lowPrice,
      });

  NotificationDataResponse copyWith({
    String? id,
    String? instrumentExchange,
    String? instrumentId,
    String? instrumentName,
    String? scannerName,
    String? patternName,
    String? timeFrame,
    bool? isHighBreakout,
    bool? isLowBreakout,
    bool? isEnable,
    String? entryDateTime,
    num? highPrice,
    num? lowPrice,
  }) {
    return NotificationDataResponse(
      id: id ?? this.id,
      instrumentExchange: instrumentExchange ?? this.instrumentExchange,
      instrumentId: instrumentId ?? this.instrumentId,
      instrumentName: instrumentName ?? this.instrumentName,
      scannerName: scannerName ?? this.scannerName,
      patternName: patternName ?? this.patternName,
      timeFrame: timeFrame ?? this.timeFrame,
      isHighBreakout: isHighBreakout ?? this.isHighBreakout,
      isLowBreakout: isLowBreakout ?? this.isLowBreakout,
      isEnable: isEnable ?? this.isEnable,
      entryDateTime: entryDateTime ?? this.entryDateTime,
      highPrice: highPrice ?? this.highPrice,
      lowPrice: lowPrice ?? this.lowPrice,
    );
  }

  NotificationDataResponse.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    instrumentExchange = json['instrument_exchange'];
    instrumentId = json['instrument_id'];
    instrumentName = json['instrument_name'];
    scannerName = json['scanner_name'];
    patternName = json['pattern_name'];
    timeFrame = json['time_frame'];
    isHighBreakout = json['is_high_breakout'];
    isLowBreakout = json['is_low_breakout'];
    isEnable = json['is_enable'];
    entryDateTime = json['entry_date_time'];
    highPrice = json['high_price'];
    lowPrice = json['low_price'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['instrument_exchange'] = instrumentExchange;
    data['instrument_id'] = instrumentId;
    data['instrument_name'] = instrumentName;
    data['scanner_name'] = scannerName;
    data['pattern_name'] = patternName;
    data['time_frame'] = timeFrame;
    data['is_high_breakout'] = isHighBreakout;
    data['is_low_breakout'] = isLowBreakout;
    data['is_enable'] = isEnable;
    data['entry_date_time'] = entryDateTime;
    data['high_price'] = highPrice;
    data['low_price'] = lowPrice;
    return data;
  }
}

class CreateNotificationAlertReq {
  String? id;
  String? userId;
  String? scannerId;
  String? patternId;
  String? instrumentId;
  String? timeFrameId;
  bool? isHighBreakout;
  bool? isLowBreakout;

  CreateNotificationAlertReq({
    required this.userId,
    required this.scannerId,
    required this.instrumentId,
    this.id,
    this.patternId,
    this.timeFrameId,
    this.isHighBreakout,
    this.isLowBreakout,
  });

  CreateNotificationAlertReq.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    scannerId = json['scanner_id'];
    patternId = json['pattern_id'];
    instrumentId = json['instrument_id'];
    timeFrameId = json['time_frame_id'];
    isHighBreakout = json['is_high_breakout'];
    isLowBreakout = json['is_low_breakout'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['user_id'] = userId;
    data['scanner_id'] = scannerId;
    data['pattern_id'] = patternId;
    data['instrument_id'] = instrumentId;
    data['time_frame_id'] = timeFrameId;
    data['is_high_breakout'] = isHighBreakout ?? false;
    data['is_low_breakout'] = isLowBreakout ?? false;
    return data;
  }
}

class CreateNotificationAlertResponse {
  String? id;
  num? currentPrice;

  CreateNotificationAlertResponse.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    currentPrice = json['current_price'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['current_price'] = currentPrice;
    return data;
  }
}

class TriggeredNotificationResponse {
  String? scannerName;
  List<Notifications>? notifications;

  // TODO : Not Getting From API
  Map<String, List<Notifications>>? groupedNotificationList;

  TriggeredNotificationResponse({
    this.scannerName,
    this.notifications,
    this.groupedNotificationList = const {},
  });

  TriggeredNotificationResponse.fromJson(Map<String, dynamic> json) {
    scannerName = json['scanner_name'];
    if (json['notifications'] != null) {
      notifications = <Notifications>[];
      json['notifications'].forEach((v) {
        notifications!.add(Notifications.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['scanner_name'] = scannerName;
    if (notifications != null) {
      data['notifications'] =
          notifications!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Notifications {
  String? patternName;
  String? exachange;
  String? instrument;
  String? tradingSymbol;
  String? timeFrame;
  String? callType;
  bool? isHighBreakout;
  bool? isLowBreakout;
  String? triggerTime;
  num? price;

  Notifications(
      {this.patternName,
        this.exachange,
        this.instrument,
        this.tradingSymbol,
        this.timeFrame,
        this.callType,
        this.isHighBreakout,
        this.isLowBreakout,
        this.triggerTime,
        this.price});

  Notifications.fromJson(Map<String, dynamic> json) {
    patternName = json['pattern_name'];
    exachange = json['exachange'];
    instrument = json['instrument'];
    tradingSymbol = json['trading_symbol'];
    timeFrame = json['time_frame'];
    callType = json['call_type'];
    isHighBreakout = json['is_high_breakout'];
    isLowBreakout = json['is_low_breakout'];
    triggerTime = json['trigger_time'];
    price = json['price'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['pattern_name'] = patternName;
    data['exachange'] = exachange;
    data['instrument'] = instrument;
    data['trading_symbol'] = tradingSymbol;
    data['time_frame'] = timeFrame;
    data['call_type'] = callType;
    data['is_high_breakout'] = isHighBreakout;
    data['is_low_breakout'] = isLowBreakout;
    data['trigger_time'] = triggerTime;
    data['price'] = price;
    return data;
  }
}