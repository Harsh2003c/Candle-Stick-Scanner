class AlertListResponse {
  String? id;
  String? exchange;
  String? symbolCode;
  String? symbol;
  String? companyName;
  num? triggerPrice;
  String? triggerDateTime;
  bool? isTriggered;
  num? entryTimePrice;
  String? entryDateTime;
  num? exchangeCode;

  AlertListResponse(
      {this.id,
        this.exchange,
        this.symbolCode,
        this.symbol,
        this.companyName,
        this.triggerPrice,
        this.triggerDateTime,
        this.isTriggered,
        this.entryTimePrice,
        this.entryDateTime,
        this.exchangeCode});

  AlertListResponse.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    exchange = json['exchange'];
    symbolCode = json['symbol_code'];
    symbol = json['symbol'];
    companyName = json['company_name'];
    triggerPrice = json['trigger_price'];
    triggerDateTime = json['trigger_date_time'];
    isTriggered = json['is_triggered'];
    entryTimePrice = json['entry_time_price'];
    entryDateTime = json['entry_date_time'];
    exchangeCode = json['exchange_code'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['exchange'] = exchange;
    data['symbol_code'] = symbolCode;
    data['symbol'] = symbol;
    data['company_name'] = companyName;
    data['trigger_price'] = triggerPrice;
    data['trigger_date_time'] = triggerDateTime;
    data['is_triggered'] = isTriggered;
    data['entry_time_price'] = entryTimePrice;
    data['entry_date_time'] = entryDateTime;
    data['exchange_code'] = exchangeCode;
    return data;
  }
}

class ExchangeListResponse {
  String? exchange;
  String? exchangeCode;
  String? displayName;

  ExchangeListResponse({this.exchange, this.exchangeCode});

  ExchangeListResponse.fromJson(Map<String, dynamic> json) {
    exchange = json['exchange'];
    exchangeCode = json['exchange_code'];
    displayName = json['display_name'];
    // if((exchange ?? "").toLowerCase().contains('binance')){
    //   exchange = "Crypto";
    // }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['exchange'] = exchange;
    data['exchange_code'] = exchangeCode;
    data['display_name'] = displayName;
    return data;
  }
}

class SymbolListResponse {
  String? id;
  String? instrumentToken;
  String? instrument;
  String? tradingSymbol;
  int? decimalDigits;

  SymbolListResponse({this.id, this.instrumentToken, this.instrument, this.tradingSymbol});

  SymbolListResponse.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    instrumentToken = json['instrument_token'];
    instrument = json['instrument'];
    tradingSymbol = json['trading_symbol'];
    decimalDigits = json['decimal_digits'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['instrument_token'] = instrumentToken;
    data['instrument'] = instrument;
    data['trading_symbol'] = tradingSymbol;
    data['decimal_digits'] = decimalDigits;
    return data;
  }
}

class CreatePriceAlertReq {
  String? id;
  String? userId;
  String? instrumentId;
  double? alertPrice;

  CreatePriceAlertReq({
    this.id,
    required this.userId,
    required this.instrumentId,
    required this.alertPrice
  });

  CreatePriceAlertReq.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    instrumentId = json['instrument_id'];
    alertPrice = json['alert_price'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['user_id'] = userId;
    data['instrument_id'] = instrumentId;
    data['alert_price'] = alertPrice;
    return data;
  }
}
