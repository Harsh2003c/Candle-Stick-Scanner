import 'dart:convert';
import 'dart:core';
import 'dart:io';

import 'package:android_id/android_id.dart';
import 'package:css_flutter/Presentation/CustomWidgets/CustomEditBox.dart';
import 'package:css_flutter/Presentation/CustomWidgets/MultiSelectDropDown.dart';
import 'package:css_flutter/Presentation/CustomWidgets/PriceRangeIndicator.dart';
import 'package:css_flutter/Utils/DateFormats.dart';
import 'package:css_flutter/Utils/Extensions.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
// import 'package:fl_chart/fl_chart.dart';
import 'package:device_info_plus/device_info_plus.dart';

import '../CustomWidgets/GenericDropDown.dart';

class TestScreen extends StatefulWidget {
  const TestScreen({super.key});

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {

  List<String> countryList = [
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
  ];

  final List<CountryModel> _countryList = [
    CountryModel(id: '1', name: 'India', code: 'IN'),
    CountryModel(id: '2', name: 'United States', code: 'US'),
    CountryModel(id: '3', name: 'Canada', code: 'CA'),
    CountryModel(id: '4', name: 'Germany', code: 'DE'),
    CountryModel(id: '5', name: 'Australia', code: 'AU'),
  ];

  final List<Country> countryList2 = [
    Country('IN', 'India'),
    Country('US', 'United States'),
    Country('UK', 'United Kingdom'),
  ];

  Set<Country> selectedCountries = {};

  String selectCountry = '3';
  CountryModel? selectedCountry;
  String deviceUniqueId = '';

  final TextEditingController countryController = TextEditingController();

  StockData? stockData;

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  TextEditingValue? _initialValue;
  CountryModel? _selectedCountry;
  
  @override
  void initState() {
    getData();
    getDeviceUniqueId().then((value) {
      // 994b4dde133435d2
      deviceUniqueId = value ?? '';
      setState(() {});
      printLog(tag: 'Device Unique ID', msg: value ?? 'No ID found');
    });
    super.initState();
  }
  
  void getData() async {
    stockData = await loadStockDataFromAssets();
    printLog(tag: '', msg: '${stockData == null}');
  }

  Future<StockData> loadStockDataFromAssets() async {
    final jsonString = await rootBundle.loadString('assets/images/dummy.json');
    final jsonData = json.decode(jsonString);
    return StockData.fromJson(jsonData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        actionsList: [
          SharedWidgets.appBarNotificationBtn(onTap: () {})
        ],
      ),
      body: Padding(
        padding: Constant.appPadding,
        child: Column(
          children: [
            InkWell(
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: deviceUniqueId));
              },
              child: SharedWidgets.textMedium(
                text: deviceUniqueId,
                textSize: 18
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                SharedWidgets.genericDropDown<String>(
                  width: Get.width * 0.2,
                  itemList: countryList,
                  selectedItem: selectCountry,
                  getLabel: (item) => item.toString(),
                  onSelectItem: ({selected}) {
                    printLog(tag: 'selected', msg: '$selected');
                  },
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CustomEditBox(
                    hintText: 'Name',
                  ),
                )
              ],
            ),
            const SizedBox(height: 20),
            SharedWidgets.commonButton(
              title: 'Apply'
            ),
            /*PriceRangeIndicator(
              minValue: 0.0,
              maxValue: 100.0,
              currentValue: 100,
              leftTitle: 'Day Low',
              rightTitle: 'Day High',
            ),*/
            const SizedBox(height: 20),
            SharedWidgets.textMedium(
              text: '2025-06-06T00:00:00'.formatDate(DateFormats.dateAtTime)
            ),
            const SizedBox(height: 50),

           /* MultiSelectDropDown<Country>(
              items: countryList2,
              selectedItems: selectedCountries,
              getLabel: (country) => country.name,
              onSelectionChanged: (selected) {
                setState(() {
                  selectedCountries = selected;
                });
              },
              hint: 'Select countries',
            )*/

            /*GenericDropDown<CountryModel>(
              label: 'Country',
              hintText: 'Select your country',
              errorMessage: 'Country is required',
              currentControllerValue: _initialValue,
              textController: _controller,
              focusNode: _focusNode,
              getLabel: (item) => item.name,
              getSubLabel: (item) => '(${item.code})',
              showSubString: true,
              optionsBuilder: (TextEditingValue value) async {
                // Simulate network delay
                await Future.delayed(Duration(milliseconds: 300));
                return _countryList.where((country) =>
                    country.name.toLowerCase().contains(value.text.toLowerCase()));
              },
              onSelect: (selected) {
                setState(() {
                  _selectedCountry = selected;
                  _controller.text = selected.name;
                });
              },
            )*/

            /*SizedBox(
              height: 200,
              width: Get.width,
              child: CandlestickChart(
                CandlestickChartData(
                  gridData: FlGridData(
                    show: false
                  ),
                  titlesData: FlTitlesData(
                    show: false
                  ),
                  borderData: FlBorderData(
                    show: false
                  ),
                  candlestickTouchData: CandlestickTouchData(
                    enabled: false
                  ),
                  candlestickPainter: DefaultCandlestickPainter(
                    candlestickStyleProvider: (spot, index) {
                      final generalColor = spot.isUp ? const Color(0xFF4CAF50) : const Color(0xFFEF5350);
                      return CandlestickStyle(
                        lineColor: generalColor,
                        lineWidth: 1,
                        bodyStrokeColor: generalColor,
                        bodyStrokeWidth: 10,
                        bodyFillColor: generalColor,
                        bodyWidth: 1,
                        bodyRadius: 0
                      );
                    },
                  ),
                  candlestickSpots: stockData?.candles.asMap().entries.map((entry) {
                    final index = entry.key;
                    final e = entry.value;
                    return CandlestickSpot(
                      x: index.toDouble(),
                      open: e.open,
                      high: e.high,
                      low: e.low,
                      close: e.close,
                    );
                  }).toList()
                )
              ),
            ),*/

            // TrendAnalysisGauge(
            //   value: 0.25,
            //   label: 'Buy'
            // ),
            /*SizedBox(
              height: 200,
              child: CandlestickChart(
                data: candles,
                barWidth: 10,
                animationDuration: Duration(milliseconds: 800),
              ),
            )*/
          ],
        ),
      ),
    );
  }

  // crate a methode to get device unique id using package:device_info_plus/device_info_plus.dart
  // Future<String?> getDeviceUniqueId() async {
  //   final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
  //   String? uniqueId = '';
  //   if (Platform.isAndroid) {
  //     final AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
  //     uniqueId = androidInfo.androidId; // Unique ID for Android
  //   } else if (Platform.isIOS) {
  //     final IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
  //     uniqueId = iosInfo.identifierForVendor; // Unique ID for iOS
  //   }
  //   return uniqueId;
  // }

// crate a methode to get device unique id using package:android_id/android_id.dart
  Future<String?> getDeviceUniqueId() async {
    final AndroidId androidId = AndroidId();
    String? uniqueId = await androidId.getId();
    printLog(tag: 'Device Unique ID', msg: uniqueId ?? 'No ID found');
    return uniqueId;
  }

}

class Country {
  final String id;
  final String name;

  Country(this.id, this.name);
}


class CandleData {
  final double open;
  final double high;
  final double low;
  final double close;
  final int volume;

  CandleData({
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.volume,
  });

  factory CandleData.fromJson(Map<String, dynamic> json) {
    return CandleData(
      open: json['open'].toDouble(),
      high: json['high'].toDouble(),
      low: json['low'].toDouble(),
      close: json['close'].toDouble(),
      volume: json['volume'],
    );
  }
}

class StockData {
  final List<String> timeWindows;
  final List<CandleData> candles;

  StockData({
    required this.timeWindows,
    required this.candles,
  });

  factory StockData.fromJson(Map<String, dynamic> json) {
    return StockData(
      timeWindows: List<String>.from(json['timeWindows']),
      candles: (json['candles'] as List)
          .map((e) => CandleData.fromJson(e))
          .toList(),
    );
  }
}

class CountryModel {
  final String id;
  final String name;
  final String code;

  CountryModel({required this.id, required this.name, required this.code});
}