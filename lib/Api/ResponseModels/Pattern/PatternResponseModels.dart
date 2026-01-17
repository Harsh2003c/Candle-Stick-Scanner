import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/PriceAlerts/PriceAlertsApiResponses.dart';

class PatternStockListReq {
  String? patternId;
  int? skip;
  int? take;
  List<Filters>? filters;

  PatternStockListReq({
    this.skip,
    this.take,
    this.patternId,
    this.filters
  });

  PatternStockListReq.fromJson(Map<String, dynamic> json) {
    patternId = json['pattern_id'];
    skip = json['skip'];
    take = json['take'];
    if (json['filters'] != null) {
      filters = <Filters>[];
      json['filters'].forEach((v) {
        filters!.add(Filters.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['pattern_id'] = patternId;
    data['skip'] = skip;
    data['take'] = take;
    if (filters != null) {
      data['filters'] = filters!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Filters {
  String? instrumentId;
  List<String>? timeFrameIds;

  Filters({this.instrumentId, this.timeFrameIds});

  Filters.fromJson(Map<String, dynamic> json) {
    instrumentId = json['instrument_id'];
    timeFrameIds = json['time_frame_ids'].cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['instrument_id'] = instrumentId;
    data['time_frame_ids'] = timeFrameIds;
    return data;
  }
}

class PatternFilterData {
  final ExchangeListResponse exchange;
  final SymbolListResponse symbol;
  final List<TimeFrame> timeFrame;

  const PatternFilterData({
    required this.exchange,
    required this.symbol,
    required this.timeFrame,
  });

  factory PatternFilterData.fromJson(Map<String, dynamic> json) {
    return PatternFilterData(
      exchange: ExchangeListResponse.fromJson(json['exchange']),
      symbol: SymbolListResponse.fromJson(json['symbol']),
      timeFrame: (json['timeFrame'] as List)
          .map((e) => TimeFrame.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'exchange': exchange.toJson(),
      'symbol': symbol.toJson(),
      'timeFrame': timeFrame.map((e) => e.toJson()).toList(),
    };
  }
}

class PatternListResponseData {
  List<PatternStockData>? calles;
  int? total;

  PatternListResponseData({this.calles, this.total});

  PatternListResponseData.fromJson(Map<String, dynamic> json) {
    if (json['calles'] != null) {
      calles = <PatternStockData>[];
      json['calles'].forEach((v) {
        calles!.add(new PatternStockData.fromJson(v));
      });
    }
    total = json['total'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (calles != null) {
      data['calles'] = calles!.map((v) => v.toJson()).toList();
    }
    data['total'] = total;
    return data;
  }
}

class PatternStockData {
  String? instrumentExchange;
  String? instrumentName;
  String? companyName;
  String? timeFrame;
  String? lastCandleOhlc;
  List<LastCandles>? lastCandles;
  String? callTime;
  String? callType;
  String? candleDescription;
  String? technicalAnalysis;

  PatternStockData(
      {this.instrumentExchange,
        this.instrumentName,
        this.companyName,
        this.timeFrame,
        this.lastCandleOhlc,
        this.lastCandles,
        this.callTime,
        this.callType,
        this.candleDescription,
        this.technicalAnalysis});

  PatternStockData.fromJson(Map<String, dynamic> json) {
    instrumentExchange = json['instrument_exchange'];
    instrumentName = json['instrument_name'];
    companyName = json['company_name'];
    timeFrame = json['time_frame'];
    lastCandleOhlc = json['last_candle_ohlc'];
    if (json['last_candles'] != null) {
      lastCandles = <LastCandles>[];
      json['last_candles'].forEach((v) {
        lastCandles!.add(LastCandles.fromJson(v));
      });
    }
    callTime = json['call_time'];
    callType = json['call_type'];
    candleDescription = json['candle_description'];
    technicalAnalysis = json['technical_analysis'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['instrument_exchange'] = instrumentExchange;
    data['instrument_name'] = instrumentName;
    data['company_name'] = companyName;
    data['time_frame'] = timeFrame;
    data['last_candle_ohlc'] = lastCandleOhlc;
    if (lastCandles != null) {
      data['last_candles'] = lastCandles!.map((v) => v.toJson()).toList();
    }
    data['call_time'] = callTime;
    data['call_type'] = callType;
    data['candle_description'] = candleDescription;
    data['technical_analysis'] = technicalAnalysis;
    return data;
  }
}

class LastCandles {
  String? time;
  num? open;
  num? high;
  num? low;
  num? close;

  LastCandles({this.time, this.open, this.high, this.low, this.close});

  LastCandles.fromJson(Map<String, dynamic> json) {
    time = json['time'];
    open = json['open'];
    high = json['high'];
    low = json['low'];
    close = json['close'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['time'] = time;
    data['open'] = open;
    data['high'] = high;
    data['low'] = low;
    data['close'] = close;
    return data;
  }
}