import 'package:css_flutter/Utils/AppController.dart';

class DayBreakOutResponse {
  List<BreakOutData>? higherList;
  List<BreakOutData>? lowerList;

  DayBreakOutResponse({this.higherList, this.lowerList});

  DayBreakOutResponse.fromJson(Map<String, dynamic> json) {
    if (json['higher_list'] != null) {
      higherList = <BreakOutData>[];
      json['higher_list'].forEach((v) {
        higherList!.add(BreakOutData.fromJson(v));
      });
    }
    if (json['lower_list'] != null) {
      lowerList = <BreakOutData>[];
      json['lower_list'].forEach((v) {
        lowerList!.add(BreakOutData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (higherList != null) {
      data['higher_list'] = higherList!.map((v) => v.toJson()).toList();
    }
    if (lowerList != null) {
      data['lower_list'] = lowerList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class BreakOutData {
  String? instrumentExchange;
  String? instrumentId;
  String? instrumentName;
  String? companyName;
  num? currentPrice;
  num? high;
  num? low;
  num? prvDayClose;
  num? todayOpen;

  num? highPercentage;
  num? lowPercentage;

  BreakOutData({
    this.instrumentExchange,
    this.instrumentId,
    this.instrumentName,
    this.companyName,
    this.currentPrice,
    this.high,
    this.low,
    this.prvDayClose,
    this.todayOpen,
    this.highPercentage,
    this.lowPercentage,
  });

  BreakOutData.fromJson(Map<String, dynamic> json) {
    instrumentExchange = json['instrument_exchange'];
    instrumentId = json['symbol_id'];
    instrumentName = json['instrument_name'];
    companyName = json['company_name'];
    currentPrice = json['current_price'];
    high = json['high'];
    low = json['low'];
    prvDayClose = json['prv_day_close'];
    todayOpen = json['today_open'];

    final num diff = (high ?? 0) - (currentPrice ?? 0);
    highPercentage = ((diff / (currentPrice ?? 0)) * 100);

    final num diff2 = (low ?? 0) - (currentPrice ?? 0);
    lowPercentage = ((diff2 / (currentPrice ?? 0)) * 100);

    // printLog(tag: "$instrumentName - highPercentage", msg: "$highPercentage");
    // printLog(tag: "$instrumentName - lowPercentage", msg: "$lowPercentage");
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['instrument_exchange'] = instrumentExchange;
    data['symbol_id'] = instrumentId;
    data['instrument_name'] = instrumentName;
    data['company_name'] = companyName;
    data['current_price'] = currentPrice;
    data['high'] = high;
    data['low'] = low;
    data['prv_day_close'] = prvDayClose;
    data['today_open'] = todayOpen;
    return data;
  }
}

class TimeFrameData {
  String? timeFrame;
  num? timeFrameMin;
  List<Candle>? candles;

  TimeFrameData({this.timeFrame, this.timeFrameMin, this.candles});

  TimeFrameData.fromJson(Map<String, dynamic> json) {
    timeFrame = json['timeFrame'];
    timeFrameMin = json['timeFrameMin'];
    if (json['candles'] != null) {
      candles = <Candle>[];
      json['candles'].forEach((v) {
        candles!.add(Candle.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['timeFrame'] = timeFrame;
    data['timeFrameMin'] = timeFrameMin;
    if (candles != null) {
      data['candles'] = candles!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Candle {
  String? dateTime;
  double? open;
  double? high;
  double? low;
  double? close;
  int? volume;

  Candle({this.dateTime, this.open, this.high, this.low, this.close, this.volume});

  Candle.fromJson(Map<String, dynamic> json) {
    dateTime = json['dateTime'];
    open = (json['open'] as num?)?.toDouble();
    high = (json['high'] as num?)?.toDouble();
    low = (json['low'] as num?)?.toDouble();
    close = (json['close'] as num?)?.toDouble();
    volume = json['volume'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['dateTime'] = dateTime;
    data['open'] = open;
    data['high'] = high;
    data['low'] = low;
    data['close'] = close;
    data['volume'] = volume;
    return data;
  }
}