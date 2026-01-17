class GapUpDownData {
  List<GapData>? gapUpList;
  List<GapData>? gapDownList;

  GapUpDownData({this.gapUpList, this.gapDownList});

  GapUpDownData.fromJson(Map<String, dynamic> json) {
    if (json['gapuplist'] != null) {
      gapUpList = <GapData>[];
      json['gapuplist'].forEach((v) {
        gapUpList!.add(GapData.fromJson(v));
      });
    }
    if (json['gapdownlist'] != null) {
      gapDownList = <GapData>[];
      json['gapdownlist'].forEach((v) {
        gapDownList!.add(GapData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (gapUpList != null) {
      data['gapuplist'] = gapUpList!.map((v) => v.toJson()).toList();
    }
    if (gapDownList != null) {
      data['gapdownlist'] = gapDownList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class GapData {
  String? instrumentExchange;
  String? instrumentName;
  String? companyName;
  num? todayOpen;
  num? prvClose;
  num? currentPrice;

  GapData(
      {this.instrumentExchange,
        this.instrumentName,
        this.companyName,
        this.todayOpen,
        this.prvClose,
        this.currentPrice});

  GapData.fromJson(Map<String, dynamic> json) {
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