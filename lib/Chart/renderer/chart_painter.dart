import 'dart:async' show StreamSink;

import 'package:flutter/material.dart';

import '../../Utils/AppController.dart';
import '../entity/info_window_entity.dart';
import '../entity/k_line_entity.dart';
import '../utils/date_format_util.dart';
import '../utils/number_util.dart';
import 'base_chart_painter.dart';
import 'base_chart_renderer.dart';
import 'main_renderer.dart';
import 'secondary_renderer.dart';
import 'vol_renderer.dart';

class TrendLine {
  final Offset p1;
  final Offset p2;
  final double maxHeight;
  final double scale;

  TrendLine(this.p1, this.p2, this.maxHeight, this.scale);
}

double? trendLineX;

double getTrendLineX() {
  return trendLineX ?? 0;
}

class ChartPainter extends BaseChartPainter {
  final List<TrendLine> lines; //For TrendLine
  final bool isTrendLine; //For TrendLine
  bool isrecordingCord = false; //For TrendLine
  final double selectY; //For TrendLine
  static get maxScrollX => BaseChartPainter.maxScrollX;
  late BaseChartRenderer mMainRenderer;
  BaseChartRenderer? mVolRenderer, mSecondaryRenderer;
  StreamSink<InfoWindowEntity?>? sink;
  Color? upColor, dnColor;
  Color? ma5Color, ma10Color, ma30Color;
  Color? volColor;
  Color? macdColor, difColor, deaColor, jColor;
  int fixedLength;
  List<int> maDayList;
  final ChartColors chartColors;
  late Paint selectPointPaint, selectorBorderPaint, nowPricePaint;
  final ChartStyle chartStyle;
  final bool hideGrid;
  final bool showNowPrice;
  final VerticalTextAlignment verticalTextAlignment;
  final Color dottedLineColor;

  ChartPainter(
    this.chartStyle,
    this.chartColors, {
    required this.lines, //For TrendLine
    required this.isTrendLine, //For TrendLine
    required this.selectY, //For TrendLine
    tradeList,
    required datas,
    required scaleX,
    required scrollX,
    required isLongPass,
    required selectX,
    required xFrontPadding,
    isOnTap,
    isTapShowInfoDialog,
    required this.verticalTextAlignment,
    mainState,
    volHidden,
    secondaryState,
    this.sink,
    bool isLine = false,
    bool isBar = false,
    this.hideGrid = false,
    this.showNowPrice = true,
    this.fixedLength = 2,
    this.maDayList = const [5, 10, 20],
        this.dottedLineColor = Colors.white,
  }) : super(chartStyle,
            datas: datas,
            // tradeList: tradeList,
            scaleX: scaleX,
            scrollX: scrollX,
            isLongPress: isLongPass,
            isOnTap: isOnTap,
            isTapShowInfoDialog: isTapShowInfoDialog,
            selectX: selectX,
            mainState: mainState,
            volHidden: volHidden,
            secondaryState: secondaryState,
            xFrontPadding: xFrontPadding,
            isLine: isLine,
    isBar: isBar,) {
    selectPointPaint = Paint()
      ..isAntiAlias = true
      ..strokeWidth = 0.5
      ..color = this.chartColors.selectFillColor;
    selectorBorderPaint = Paint()
      ..isAntiAlias = true
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke
      ..color = this.chartColors.selectBorderColor;
    nowPricePaint = Paint()
      ..strokeWidth = this.chartStyle.nowPriceLineWidth
      ..isAntiAlias = true;
  }

  @override
  void initChartRenderer() {
    if (datas != null && datas!.isNotEmpty) {
      var t = datas![0];
      fixedLength =
          NumberUtil.getMaxDecimalLength(t.open, t.close, t.high, t.low);
    }
    mMainRenderer = MainRenderer(
      mMainRect,
      mMainMaxValue,
      mMainMinValue,
      mTopPadding,
      mainState,
      isLine,
      isBar,
      fixedLength,
      this.chartStyle,
      this.chartColors,
      this.scaleX,
      verticalTextAlignment,
      maDayList,
    );
    if (mVolRect != null) {
      mVolRenderer = VolRenderer(mVolRect!, mVolMaxValue, mVolMinValue,
          mChildPadding, fixedLength, this.chartStyle, this.chartColors);
    }
    if (mSecondaryRect != null) {
      mSecondaryRenderer = SecondaryRenderer(
          mSecondaryRect!,
          mSecondaryMaxValue,
          mSecondaryMinValue,
          mChildPadding,
          secondaryState,
          fixedLength,
          chartStyle,
          chartColors);
    }
  }

  @override
  void drawBg(Canvas canvas, Size size) {
    Paint mBgPaint = Paint();
    Gradient mBgGradient = LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: chartColors.bgColor,
    );
    Rect mainRect =
        Rect.fromLTRB(0, 0, mMainRect.width, mMainRect.height + mTopPadding);
    canvas.drawRect(
        mainRect, mBgPaint..shader = mBgGradient.createShader(mainRect));

    if (mVolRect != null) {
      Rect volRect = Rect.fromLTRB(
          0, mVolRect!.top - mChildPadding, mVolRect!.width, mVolRect!.bottom);
      canvas.drawRect(
          volRect, mBgPaint..shader = mBgGradient.createShader(volRect));
    }

    if (mSecondaryRect != null) {
      Rect secondaryRect = Rect.fromLTRB(0, mSecondaryRect!.top - mChildPadding,
          mSecondaryRect!.width, mSecondaryRect!.bottom);
      canvas.drawRect(secondaryRect,
          mBgPaint..shader = mBgGradient.createShader(secondaryRect));
    }
    Rect dateRect =
        Rect.fromLTRB(0, size.height - mBottomPadding, size.width, size.height);
    canvas.drawRect(
        dateRect, mBgPaint..shader = mBgGradient.createShader(dateRect));
  }

  @override
  void drawGrid(canvas) {
    if (!hideGrid) {
      mMainRenderer.drawGrid(canvas, mGridRows, mGridColumns);
      mVolRenderer?.drawGrid(canvas, mGridRows, mGridColumns);
      mSecondaryRenderer?.drawGrid(canvas, mGridRows, mGridColumns);
    }
  }

  @override
  void drawChart(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(mTranslateX * scaleX, 0.0);
    canvas.scale(scaleX, 1.0);
    for (int i = mStartIndex; datas != null && i <= mStopIndex; i++) {
      KLineEntity? curPoint = datas?[i];
      if (curPoint == null) continue;
      KLineEntity lastPoint = i == 0 ? curPoint : datas![i - 1];


      mPointWidth = getPointWidth(size.width,mStopIndex+1);
      // printLog(tag: "check x start point",msg: "print curX: => $i * $mPointWidth == ${size.width}");
      double curX = getX(i);
      // printLog(tag: "check x ",msg: "$curX");

      double lastX = i == 0 ? curX : getX(i - 1);

      mMainRenderer.drawChart(lastPoint, curPoint, lastX, curX, size, canvas);
      mVolRenderer?.drawChart(lastPoint, curPoint, lastX, curX, size, canvas);
      mSecondaryRenderer?.drawChart(lastPoint, curPoint, lastX, curX, size, canvas);
    }

    if ((isLongPress == true || (isTapShowInfoDialog && isOnTap)) &&
        isTrendLine == false) {
      drawCrossLine(canvas, size);
    }
    if (isTrendLine == true) drawTrendLines(canvas, size);
    canvas.restore();
  }

  @override
  void drawVerticalText(canvas,Size size) {
    var textStyle = getTextStyle(this.chartColors.defaultTextColor);
    if (!hideGrid) {
      mMainRenderer.drawVerticalText(canvas, textStyle, mGridRows,size);
    }
    mVolRenderer?.drawVerticalText(canvas, textStyle, mGridRows,size);
    mSecondaryRenderer?.drawVerticalText(canvas, textStyle, mGridRows,size);
  }

  @override
  void drawDate(Canvas canvas, Size size) {
    if (datas == null) return;

    double columnSpace = size.width / mGridColumns;
    double startX = getX(mStartIndex) - mPointWidth / 2;
    double stopX = getX(mStopIndex) + mPointWidth / 2;
    double x = 0.0;
    double y = 0.0;
    for (var i = 0; i <= mGridColumns; ++i) {
      double translateX = xToTranslateX(columnSpace * i);

      if (translateX >= startX && translateX <= stopX) {
        int index = indexOfTranslateX(translateX);

        if (datas?[index] == null) continue;
        TextPainter tp = getDate(datas![index].time).split(" ").length != 1
          ? getTextPainter("${getDate(datas![index].time).split(" ")[1]}\n${getDate(datas![index].time).split(" ").first}", null)
          : getTextPainter(getDate(datas![index].time).split(" ").first, null);
        y = size.height - (mBottomPadding - tp.height) / 2 - tp.height;
        x = columnSpace * i - tp.width / 2;
        // Prevent date text out of canvas
        if (x < 0) x = 0;
        if (x > size.width - tp.width) x = size.width - tp.width;
        tp.paint(canvas, Offset(x, y));
      }
    }

//    double translateX = xToTranslateX(0);
//    if (translateX >= startX && translateX <= stopX) {
//      TextPainter tp = getTextPainter(getDate(datas[mStartIndex].id));
//      tp.paint(canvas, Offset(0, y));
//    }
//    translateX = xToTranslateX(size.width);
//    if (translateX >= startX && translateX <= stopX) {
//      TextPainter tp = getTextPainter(getDate(datas[mStopIndex].id));
//      tp.paint(canvas, Offset(size.width - tp.width, y));
//    }
  }

  @override
  void drawCrossLineText(Canvas canvas, Size size) {
    var index = calculateSelectedX(selectX);
    KLineEntity point = getItem(index);

    TextPainter tp = getTextPainter(point.close, chartColors.crossTextColor);
    double textHeight = tp.height;
    double textWidth = tp.width;

    double w1 = 5;
    double w2 = 3;
    double r = textHeight / 2 + w2;
    double y = getMainY(point.close);
    double x;
    bool isLeft = false;
    if (translateXtoX(getX(index)) < mWidth / 2) {
      isLeft = false;
      x = 1;
      Path path = Path();
      path.moveTo(x, y - r);
      path.lineTo(x, y + r);
      path.lineTo(textWidth + 2 * w1, y + r);
      path.lineTo(textWidth + 2 * w1 + w2, y);
      path.lineTo(textWidth + 2 * w1, y - r);
      path.close();
      canvas.drawPath(path, selectPointPaint);
      canvas.drawPath(path, selectorBorderPaint);
      tp.paint(canvas, Offset(x + w1, y - textHeight / 2));
    } else {
      isLeft = true;
      x = mWidth - textWidth - 1 - 2 * w1 - w2;
      Path path = Path();
      path.moveTo(x, y);
      path.lineTo(x + w2, y + r);
      path.lineTo(mWidth - 2, y + r);
      path.lineTo(mWidth - 2, y - r);
      path.lineTo(x + w2, y - r);
      path.close();
      canvas.drawPath(path, selectPointPaint);
      canvas.drawPath(path, selectorBorderPaint);
      tp.paint(canvas, Offset(x + w1 + w2, y - textHeight / 2));
    }

    TextPainter dateTp =
        getTextPainter(getDate(point.time), chartColors.crossTextColor);
    textWidth = dateTp.width;
    r = textHeight / 2;
    x = translateXtoX(getX(index));
    y = size.height - mBottomPadding;

    if (x < textWidth + 2 * w1) {
      x = 1 + textWidth / 2 + w1;
    } else if (mWidth - x < textWidth + 2 * w1) {
      x = mWidth - 1 - textWidth / 2 - w1;
    }
    double baseLine = textHeight / 2;
    canvas.drawRect(
        Rect.fromLTRB(x - textWidth / 2 - w1, y, x + textWidth / 2 + w1,
            y + baseLine + r),
        selectPointPaint);
    canvas.drawRect(
        Rect.fromLTRB(x - textWidth / 2 - w1, y, x + textWidth / 2 + w1,
            y + baseLine + r),
        selectorBorderPaint);

    dateTp.paint(canvas, Offset(x - textWidth / 2, y));
    //长按显示这条数据详情
    sink?.add(InfoWindowEntity(point, isLeft: isLeft));
  }

  @override
  void drawText(Canvas canvas, KLineEntity data, double x) {
    //长按显示按中的数据
    if (isLongPress || (isTapShowInfoDialog && isOnTap)) {
      var index = calculateSelectedX(selectX);
      data = getItem(index);
    }
    //松开显示最后一条数据
    mMainRenderer.drawText(canvas, data, x);
    mVolRenderer?.drawText(canvas, data, x);
    mSecondaryRenderer?.drawText(canvas, data, x);
  }

  @override
  void drawMaxAndMin(Canvas canvas) {
    if (isLine == true) return;
    double lineSize = 20;
    double lineToTextOffset = 5;

    Paint linePaint = Paint()
      ..strokeWidth = 1
      ..color = chartColors.minColor;

    //绘制最大值和最小值
    double x = translateXtoX(getX(mMainMinIndex));
    double y = getMainY(mMainLowMinValue);
    if (x < mWidth / 2) {
      //画右边
      TextPainter tp = getTextPainter(
        mMainLowMinValue.toStringAsFixed(fixedLength),
        chartColors.minColor,
      );

      canvas.drawLine(
        Offset(x, y),
        Offset(x + lineSize, y),
        linePaint,
      );

      tp.paint(
        canvas,
        Offset(
          x + lineSize + lineToTextOffset,
          y - tp.height / 2,
        ),
      );
    } else {
      TextPainter tp = getTextPainter(
        mMainLowMinValue.toStringAsFixed(fixedLength),
        chartColors.minColor,
      );

      canvas.drawLine(
        Offset(x, y),
        Offset(x - lineSize, y),
        linePaint,
      );

      tp.paint(
        canvas,
        Offset(
          x - tp.width - lineSize - lineToTextOffset,
          y - tp.height / 2,
        ),
      );
    }
    x = translateXtoX(getX(mMainMaxIndex));
    y = getMainY(mMainHighMaxValue);
    if (x < mWidth / 2) {
      //画右边
      TextPainter tp = getTextPainter(
        mMainHighMaxValue.toStringAsFixed(fixedLength),
        chartColors.maxColor,
      );

      canvas.drawLine(
        Offset(x, y),
        Offset(x + lineSize, y),
        linePaint,
      );

      tp.paint(
        canvas,
        Offset(
          x + lineSize + lineToTextOffset,
          y - tp.height / 2,
        ),
      );
    } else {
      TextPainter tp = getTextPainter(
        mMainHighMaxValue.toStringAsFixed(fixedLength),
        chartColors.maxColor,
      );

      canvas.drawLine(
        Offset(x, y),
        Offset(x - lineSize, y),
        linePaint,
      );

      tp.paint(
        canvas,
        Offset(
          x - tp.width - lineSize - lineToTextOffset,
          y - tp.height / 2,
        ),
      );
    }
  }

  @override
  void drawNowPrice(Canvas canvas) {
    if (!this.showNowPrice) {
      return;
    }

    if (datas == null) {
      return;
    }

    double value = datas!.last.close;
    double y = getMainY(value);

    //视图展示区域边界值绘制
    if (y > getMainY(mMainLowMinValue)) {
      y = getMainY(mMainLowMinValue);
    }

    if (y < getMainY(mMainHighMaxValue)) {
      y = getMainY(mMainHighMaxValue);
    }

    // nowPricePaint
    //   ..color = value >= datas!.last.open
    //       ? this.chartColors.nowPriceUpColor
    //       : this.chartColors.nowPriceDnColor;
    // nowPricePaint.color = AppColor.white;
    nowPricePaint.color = dottedLineColor;

    double startX = 0;
    final max = -mTranslateX + mWidth / scaleX;
    final space =
        this.chartStyle.nowPriceLineSpan + this.chartStyle.nowPriceLineLength;
    while (startX < max) {
      canvas.drawLine(
          Offset(startX, y),
          Offset(startX + this.chartStyle.nowPriceLineLength, y),
          nowPricePaint);
      startX += space;
    }

    // TextPainter tp = getTextPainter(
    //     value.toStringAsFixed(fixedLength), this.chartColors.nowPriceTextColor);
    //
    // double offsetX;
    // switch (verticalTextAlignment) {
    //   case VerticalTextAlignment.left:
    //     offsetX = 0;
    //     break;
    //   case VerticalTextAlignment.right:
    //     offsetX = mWidth - tp.width;
    //     break;
    // }
    //
    // double top = y - tp.height / 2;
    // canvas.drawRect(
    //     Rect.fromLTRB(offsetX-4, top-2, offsetX + tp.width, top + tp.height + 1),
    //     nowPricePaint);
    // tp.paint(canvas, Offset(offsetX, top));


    TextPainter tp = getTextPainter(value.toStringAsFixed(fixedLength), chartColors.crossTextColor);
    double textHeight = tp.height;
    double textWidth = tp.width;

    double w1 = 5;
    double w2 = 3;
    double r = textHeight / 2 + w2;
    // double y = getMainY(value);
    double x;

    x = mWidth - textWidth - 2 * w1 - w2;
    Path path = Path();
    path.moveTo(x, y);
    path.lineTo(x + w2, y + r);
    path.lineTo(mWidth, y + r);
    path.lineTo(mWidth, y - r);
    path.lineTo(x + w2, y - r);
    path.close();
    canvas.drawPath(path, selectPointPaint);
    canvas.drawPath(path, selectorBorderPaint);
    tp.paint(canvas, Offset(x + w1 + w2, y - textHeight / 2));
  }

  // @override
  // void drawTradeIndicator(Canvas canvas,Size size, TradesDataModel tradeData) {
  //
  //   double value = tradeData.openConfirmPrice!.toDouble();
  //   double y = getMainY(value);
  //
  //   if (y > getMainY(mMainLowMinValue)) {
  //     y = getMainY(mMainLowMinValue);
  //   }
  //
  //   if (y < getMainY(mMainHighMaxValue)) {
  //     y = getMainY(mMainHighMaxValue);
  //   }
  //
  //   Paint tradePaint = Paint();
  //
  //   tradePaint.strokeWidth = 1.5;
  //   if(tradeData.orderSide!.toLowerCase() == 'up'){
  //     tradePaint.color = chartColors.nowPriceUpColor;
  //   }else{
  //     tradePaint.color = chartColors.nowPriceDnColor;
  //   }
  //
  //   double startX = 0;
  //   final max = -mTranslateX + mWidth / scaleX;
  //   const dashLength = 3;
  //   final space = this.chartStyle.nowPriceLineSpan + dashLength;
  //   while (startX < max) {
  //     canvas.drawLine(
  //         Offset(startX, y),
  //         Offset(startX + dashLength, y),
  //         tradePaint);
  //     startX += space;
  //   }
  //
  //   // canvas.drawCircle(Offset(startX, y), 2, Paint()..color = AppColors.white);
  //
  //   TextPainter tp = getTextPainter("${tradeData.currencySymbol}${tradeData.tradeAmount!.toStringAsFixed(fixedLength)}", chartColors.crossTextColor);
  //   double textHeight = tp.height;
  //   double textWidth = tp.width;
  //
  //   double w1 = 5;
  //   double w2 = 3;
  //   double r = textHeight / 2 + w2;
  //   // double y = getMainY(value);
  //   double x;
  //   bool isLeft = true;
  //   if (isLeft) {
  //     isLeft = false;
  //     x = 1;
  //     Path path = Path();
  //     path.moveTo(x, y - r);
  //     path.lineTo(x, y + r);
  //     path.lineTo(textWidth + 4 * w1, y + r);
  //     path.lineTo(textWidth + 4 * w1 + w2, y);
  //     path.lineTo(textWidth + 4 * w1, y - r);
  //     path.close();
  //
  //     canvas.drawPath(path, tradePaint);
  //     canvas.drawPath(path, selectorBorderPaint);
  //
  //     Paint arrowPaint = Paint()
  //       ..color = AppColor.white
  //       ..strokeWidth = 1
  //       ..style = PaintingStyle.stroke;
  //
  //     if(tradeData.orderSide!.toLowerCase() == 'up'){
  //       Path arrow = Path();
  //       arrow.moveTo(x + textWidth + 8, y+3);
  //       arrow.lineTo(x + textWidth + 15, y-4);
  //       arrow.moveTo(x + textWidth + 15, y+1);
  //       arrow.lineTo(x + textWidth + 15, y-4);
  //       arrow.moveTo(x + textWidth + 15, y-4);
  //       arrow.lineTo(x + textWidth + 10, y-4);
  //       arrow.close();
  //       canvas.drawPath(arrow, arrowPaint);
  //     }else{
  //       Path arrow = Path();
  //       arrow.moveTo(x + textWidth + 8, y-4);
  //       arrow.lineTo(x + textWidth + 15, y+4);
  //       arrow.moveTo(x + textWidth + 15, y-1);
  //       arrow.lineTo(x + textWidth + 15, y+4);
  //       arrow.moveTo(x + textWidth + 15, y+4);
  //       arrow.lineTo(x + textWidth + 10, y+4);
  //       arrow.close();
  //       canvas.drawPath(arrow, arrowPaint);
  //     }
  //
  //     // double curX = getX(mStopIndex-mStartIndex);
  //     // log("check issue:$curX : ${getX(30)} : ${mStopIndex-mStartIndex} : ${size.width}");
  //     // canvas.drawCircle(Offset(curX - chartStyle.candleLineWidth, y), 2.5, Paint()..color = AppColors.white);
  //
  //     tp.paint(canvas, Offset(x + w1, y - textHeight / 2));
  //   } else {
  //     isLeft = true;
  //     x = mWidth - textWidth - 1 - 2 * w1 - w2;
  //     Path path = Path();
  //     path.moveTo(x, y);
  //     path.lineTo(x + w2, y + r);
  //     path.lineTo(mWidth - 2, y + r);
  //     path.lineTo(mWidth - 2, y - r);
  //     path.lineTo(x + w2, y - r);
  //     path.close();
  //     canvas.drawPath(path, selectPointPaint);
  //     canvas.drawPath(path, selectorBorderPaint);
  //     tp.paint(canvas, Offset(x + w1 + w2, y - textHeight / 2));
  //   }
  // }

//For TrendLine
  void drawTrendLines(Canvas canvas, Size size) {
    var index = calculateSelectedX(selectX);
    Paint paintY = Paint()
      ..color = Colors.orange
      ..strokeWidth = 1
      ..isAntiAlias = true;
    double x = getX(index);
    trendLineX = x;

    double y = selectY;
    // getMainY(point.close);

    // k线图竖线
    canvas.drawLine(Offset(x, mTopPadding),
        Offset(x, size.height - mBottomPadding), paintY);
    Paint paintX = Paint()
      ..color = Colors.orangeAccent
      ..strokeWidth = 1
      ..isAntiAlias = true;
    Paint paint = Paint()
      ..color = Colors.orange
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(-mTranslateX, y),
        Offset(-mTranslateX + mWidth / scaleX, y), paintX);
    if (scaleX >= 1) {
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(x, y), height: 15.0 * scaleX, width: 15.0),
          paint);
    } else {
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(x, y), height: 10.0, width: 10.0 / scaleX),
          paint);
    }
    if (lines.length >= 1) {
      lines.forEach((element) {
        var y1 = -((element.p1.dy - 35) / element.scale) + element.maxHeight;
        var y2 = -((element.p2.dy - 35) / element.scale) + element.maxHeight;
        var a = (trendLineMax! - y1) * trendLineScale! + trendLineContentRec!;
        var b = (trendLineMax! - y2) * trendLineScale! + trendLineContentRec!;
        var p1 = Offset(element.p1.dx, a);
        var p2 = Offset(element.p2.dx, b);
        canvas.drawLine(
            p1,
            element.p2 == Offset(-1, -1) ? Offset(x, y) : p2,
            Paint()
              ..color = Colors.yellow
              ..strokeWidth = 2);
      });
    }
  }

  ///画交叉线
  void drawCrossLine(Canvas canvas, Size size) {
    var index = calculateSelectedX(selectX);
    KLineEntity point = getItem(index);
    Paint paintY = Paint()
      ..color = this.chartColors.vCrossColor
      ..strokeWidth = this.chartStyle.vCrossWidth
      ..isAntiAlias = true;
    double x = getX(index);
    double y = getMainY(point.close);
    // k线图竖线
    canvas.drawLine(Offset(x, mTopPadding),
        Offset(x, size.height - mBottomPadding), paintY);

    Paint paintX = Paint()
      ..color = this.chartColors.hCrossColor
      ..strokeWidth = this.chartStyle.hCrossWidth
      ..isAntiAlias = true;
    // k线图横线
    canvas.drawLine(Offset(-mTranslateX, y),
        Offset(-mTranslateX + mWidth / scaleX, y), paintX);
    if (scaleX >= 1) {
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(x, y), height: 2.0 * scaleX, width: 2.0),
          paintX);
    } else {
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(x, y), height: 2.0, width: 2.0 / scaleX),
          paintX);
    }
  }

  TextPainter getTextPainter(text, color) {
    color ??= this.chartColors.defaultTextColor;
    TextSpan span = TextSpan(text: "$text", style: getTextStyle(color));
    TextPainter tp = TextPainter(text: span, textDirection: TextDirection.ltr);
    tp.layout();
    return tp;
  }

  String getDate(int? date) => dateFormat(
      DateTime.fromMillisecondsSinceEpoch(
          date ?? DateTime.now().millisecondsSinceEpoch),
      mFormats);

  double getMainY(double y) => mMainRenderer.getY(y);

  /// 点是否在SecondaryRect中
  bool isInSecondaryRect(Offset point) {
    return mSecondaryRect?.contains(point) ?? false;
  }

  /// 点是否在MainRect中
  bool isInMainRect(Offset point) {
    return mMainRect.contains(point);
  }
}
