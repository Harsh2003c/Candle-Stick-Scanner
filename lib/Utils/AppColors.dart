import 'package:flutter/material.dart';

class AppColor {

  //TODO: Theme Color
  static Color primaryColor = HexColor.fromHex('#0A65E4');
  static Color secondaryColor = HexColor.fromHex('#0A0A0A');
  static Color accentColor = HexColor.fromHex("#F49A19");
  static Color appBarColor = HexColor.fromHex("#141414");
  static Color bearishColor = HexColor.fromHex("#FF5449");
  static Color bullishColor = HexColor.fromHex("#26D926");

  //TODO: Background Color
  static Color appBgColor = HexColor.fromHex("#0F0F10");
  static Color selectBgColor = HexColor.fromHex('#DC9B1830');
  static Color cardColor = HexColor.fromHex('#1E1E1F');
  static Color cardBgColor = HexColor.fromHex("#0E0E11");
  static Color bottomSheetBackColor = HexColor.fromHex('#101218');

  //TODO: Text Common Color
  static Color textWhite = HexColor.fromHex('#C9CCCF');
  static Color textBlack = HexColor.fromHex('#1C1C1C');
  static Color textRed = HexColor.fromHex('#FF4A4F');
  static Color textGray = HexColor.fromHex('#707070');

  //TODO: Border Color
  static Color bdrEtColor = HexColor.fromHex('#404040');
  static Color bdrGrayColor = HexColor.fromHex('#D7D7D7');

  //TODO: Fix Color
  static Color white = HexColor.fromHex('#ffffff');
  static Color black = HexColor.fromHex('#000000');
  static Color red = HexColor.fromHex('#ED3237');
  static Color yellow = HexColor.fromHex('#C38E22');
  static Color lightGray = HexColor.fromHex('#F3F3F3');
  static Color gray = Colors.grey;
  static Color gold = HexColor.fromHex('#E8C37D');
  static Color teal = HexColor.fromHex('#05AE84');
  static Color blue = HexColor.fromHex('#51A2F0');

  static Color textFieldBgColor = HexColor.fromHex('#25252D4D');

  static Color shimmerBaseColor = Colors.grey.withValues(alpha: 0.5);
  static Color shimmerHighlightColor = HexColor.fromHex('#707070');

  static Color strongSell = HexColor.fromHex('#f54c2f');
  static Color sell = HexColor.fromHex('#ff9900');
  static Color nuetral = HexColor.fromHex('#ffe638');
  static Color buy = HexColor.fromHex('#5fb54e');
  static Color strongBuy = HexColor.fromHex('#4caf50');

  static Color candleRed = HexColor.fromHex('#D92626');
  static Color candleGreen = HexColor.fromHex('#26D926');
}

extension HexColor on Color {
  static Color fromHex(String hexString) {
    if(hexString.isEmpty){
      hexString = "#000000";
    }
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  String toHex({bool hashSign = false, bool withAlpha = false}) {
    final alpha = (a * 255).toInt().toRadixString(16).padLeft(2, '0');
    final red = (r * 255).toInt().toRadixString(16).padLeft(2, '0');
    final green = (g * 255).toInt().toRadixString(16).padLeft(2, '0');
    final blue = (b * 255).toInt().toRadixString(16).padLeft(2, '0');

    return '${hashSign ? '#' : ''}'
        '${withAlpha ? alpha : ''}'
        '$red$green$blue'
        .toUpperCase();
  }
}

