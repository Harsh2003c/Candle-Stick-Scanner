class CandleChartData {
  String? time;
  num? open;
  num? high;
  num? low;
  num? close;

  CandleChartData({this.time, this.open, this.high, this.low, this.close});

  CandleChartData.fromJson(Map<String, dynamic> json) {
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