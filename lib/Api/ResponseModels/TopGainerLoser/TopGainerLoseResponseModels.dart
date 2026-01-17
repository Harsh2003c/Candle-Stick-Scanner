class TopGainerLoserData {
  List<GainerLoserData>? gainers;
  List<GainerLoserData>? losers;

  TopGainerLoserData({this.gainers, this.losers});

  TopGainerLoserData.fromJson(Map<String, dynamic> json) {
    if (json['gainers'] != null) {
      gainers = <GainerLoserData>[];
      json['gainers'].forEach((v) {
        gainers!.add(GainerLoserData.fromJson(v));
      });
    }
    if (json['losers'] != null) {
      losers = <GainerLoserData>[];
      json['losers'].forEach((v) {
        losers!.add(GainerLoserData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (gainers != null) {
      data['gainers'] = gainers!.map((v) => v.toJson()).toList();
    }
    if (losers != null) {
      data['losers'] = losers!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class GainerLoserData {
  String? instrumentExchange;
  String? instrumentName;
  String? companyName;
  num? todayOpen;
  num? prvClose;
  num? currentPrice;

  GainerLoserData(
      {this.instrumentExchange,
        this.instrumentName,
        this.companyName,
        this.todayOpen,
        this.prvClose,
        this.currentPrice});

  GainerLoserData.fromJson(Map<String, dynamic> json) {
    instrumentExchange = json['instrument_exchange'];
    instrumentName = json['instrument_name'];
    companyName = json['company_name'];
    todayOpen = json['today_open'];
    prvClose = json['prv_close'];
    currentPrice = json['current_price'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['instrument_exchange'] = instrumentExchange;
    data['instrument_name'] = instrumentName;
    data['company_name'] = companyName;
    data['today_open'] = todayOpen;
    data['prv_close'] = prvClose;
    data['current_price'] = currentPrice;
    return data;
  }
}