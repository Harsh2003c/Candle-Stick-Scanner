import 'package:auto_size_text/auto_size_text.dart';
import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/CandleChartData/CandleChartData.dart';
import 'package:css_flutter/Api/ResponseModels/PriceAlerts/PriceAlertsApiResponses.dart';
import 'package:css_flutter/Presentation/CommonBottomSheets/SelectExchangeBottomSheet.dart';
import 'package:css_flutter/Presentation/CommonBottomSheets/SelectScannerBottomSheet.dart';
import 'package:css_flutter/Presentation/Subscription/PurchaseSubscriptionScreen.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
// import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';

import '../Api/ResponseModels/Pattern/PatternResponseModels.dart';
import '../Chart/chart_style.dart';
import '../Chart/entity/k_line_entity.dart';
import '../Chart/k_chart_widget.dart';
import '../Chart/renderer/main_renderer.dart';

class SharedWidgets {

  static void showSnackBar({
    String? titleText = '',
    required String? messageText,
    int displayTimeInSec = 5,
    Color? textColor,
    Color? messageTextColor,
    bool isError = false,
  }) {
    if (!Get.isSnackbarOpen) {
      Get.snackbar(
        "",
        "",
        titleText: (titleText ?? '').isNotEmpty
            ? textSemiBold(text: titleText ?? '', textColor: AppColor.white)
            : const SizedBox(),
        messageText: (messageText ?? '').isNotEmpty
            ? Text(
          messageText ?? '',
          style: SharedWidgets.textStyleRegular(textColor: messageTextColor ?? AppColor.white),
        )
            : const SizedBox(),
        snackPosition: SnackPosition.TOP,
        borderRadius: 6,
        mainButton: TextButton(
          style: ButtonStyle(
            visualDensity: VisualDensity(horizontal: -4)
          ),
            onPressed: () {
              Get.closeCurrentSnackbar();
            },
            child: SharedWidgets.textSemiBold(text: '✕')
        ),
        margin: const EdgeInsets.only(left: 12, right: 12, bottom: 12),
        padding: const EdgeInsets.fromLTRB(15, 5, 15, 10),
        colorText: textColor ?? AppColor.white,
        backgroundColor: isError ? AppColor.textRed.withValues(alpha: 0.7) : AppColor.primaryColor,
        duration: Duration(seconds: displayTimeInSec),
      );
    } else {
      Get.closeCurrentSnackbar();
    }
  }

  /// Common Text Widgets

  static Widget textRegular({
    required String text,
    Color? textColor,
    double textSize = 15,
    int maxLine = 1,
    FontStyle? fontStyle,
    TextAlign? align,
    TextDecoration? textDecoration,
    FontWeight? fontWeight,
    Color? decorationColor,
  }) {
    return Text(
      text,
      maxLines: maxLine,
      textAlign: align,
      overflow: TextOverflow.ellipsis,
      style: GoogleFonts.roboto(
        color: textColor ?? AppColor.textWhite,
        fontWeight: fontWeight ?? FontWeight.w400,
        fontSize: textSize,
        decoration: textDecoration,
        decorationThickness: 0.5,
        decorationColor: decorationColor,
        fontStyle: fontStyle,
      ),
    );
  }

  static Widget autoSizeText({
    required String text,
    TextAlign textAlign = TextAlign.start,
    Color? textColor,
    double? textSize,
  }) {
    return AutoSizeText(
      text,
      minFontSize: 7,
      maxFontSize: 14,
      maxLines: 1,
      textAlign: textAlign,
      style: TextStyle(
        color: textColor ?? AppColor.white,
        fontSize: textSize,
      ),
    );
  }

  static Widget textMedium({
    required String text,
    Color? textColor,
    double textSize = 15,
    int maxLine = 1,
    TextAlign? align,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    TextDecoration? textDecoration,
    bool isUnderlineText = false,
    double? textHeight,
    Color? textDecorationColor
  }) {
    return Text(
      text,
      maxLines: maxLine,
      textAlign: align,
      overflow: TextOverflow.ellipsis,
      style: GoogleFonts.roboto(
        height: textHeight,
        shadows: isUnderlineText
            ? [
          Shadow(
              color: textColor ?? AppColor.textBlack,
              offset: const Offset(0, -2)
          )
        ]
            : [],
        color: !isUnderlineText
            ? textColor ?? AppColor.textWhite
            : Colors.transparent,
        fontWeight: fontWeight ?? FontWeight.w500,
        fontSize: textSize,
        decoration: textDecoration,
        fontStyle: fontStyle,
        decorationColor: textDecorationColor,
      ),
    );
  }

  static Widget textSemiBold({
    required String text,
    Color? textColor,
    double textSize = 15,
    int maxLine = 1,
    TextAlign? align,
    double? textHeight,
    bool isUnderlineText = false,
    FontWeight? fontWeight,
    TextDecoration? textDecoration,
    Color? textDecorationColor
  }) {
    return Text(
      text,
      maxLines: maxLine,
      textAlign: align,
      overflow: TextOverflow.ellipsis,
      style: GoogleFonts.roboto(
        shadows: isUnderlineText
            ? [
          Shadow(
              color: textColor ?? AppColor.textBlack,
              offset: const Offset(0, -2))
        ]
            : [],
        color: !isUnderlineText
            ? textColor ?? AppColor.textWhite
            : Colors.transparent,
        fontWeight: fontWeight ?? FontWeight.w600,
        fontSize: textSize,
        height: textHeight,
        decoration: textDecoration,
        decorationColor: textDecorationColor,
      ),
    );
  }


  /// Edit Text Styles

  static TextStyle textStyleRegular({
    Color? textColor,
    double textSize = 15,
    FontWeight? fontWeight,
    FontStyle? fontStyle
  }) {
    return GoogleFonts.roboto(
      color: textColor ?? AppColor.textWhite,
      fontSize: textSize,
      fontWeight: fontWeight ?? FontWeight.w400,
      fontStyle: fontStyle,
    );
  }

  static TextStyle textStyleMedium({
    Color? textColor,
    double? textSize,
    TextDecoration? textDecoration,
    FontStyle? fontStyle,
    double? height
  }) {
    return GoogleFonts.roboto(
      color: textColor ?? AppColor.textWhite,
      fontSize: textSize ?? 15,
      height: height,
      fontWeight: FontWeight.w500,
      decoration: textDecoration,
      fontStyle: fontStyle,
    );
  }

  static TextStyle textStyleSemiBold({
    Color? textColor,
    double? textSize,
    FontWeight? fontWeight,
    TextDecoration? textDecoration,
    Color? decorationColor,
  }) {
    return GoogleFonts.roboto(
      color: textColor ?? AppColor.textWhite,
      fontSize: textSize ?? 15,
      fontWeight: fontWeight ?? FontWeight.w600,
      decoration: textDecoration,
      decorationColor: decorationColor,
    );
  }


  /// Buttons

  static Widget commonButton({
    required String title,
    Function()? onClick,
    double? height,
    double? width,
    double? processIndicatorWidth,
    double? processIndicatorHeight,
    bool isBorderButton = false,
    bool isLoadingButton = false,
    bool isDisabled = false,
    double? borderRadius,
    Color? buttonColor,
    Color? titleColor,
    Color? borderColor,
    Color? prefixIconColor,
    String? prefixSvgIcon,
    IconData? prefixIcon,
    String? suffixSvgIcon,
    IconData? suffixIcon,
    double? textSize,
    double? prefixIconHeight,
    FontWeight? fontWeight,
    TextStyle? titleStyle
  }) {
    return Container(
      width: width ?? Get.width,
      height: height ?? 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius ?? AppDimensions.buttonRadius),
        border: isBorderButton
            ? Border.all(color: borderColor ?? AppColor.primaryColor)
            : null,
        // gradient: linearGradiant(color1: buttonColor, color2: buttonColor),
        color: isDisabled ? Colors.grey : buttonColor ?? AppColor.primaryColor
      ),
      child: Material(
        color: Colors.transparent,
        child: Visibility(
          visible: isLoadingButton,
          replacement: InkWell(
            // splashColor: AppColor.primaryColor.withValues(alpha: 0.2),
            // highlightColor: AppColor.primaryColor.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(borderRadius ?? AppDimensions.buttonRadius),
            onTap: () {
              if (!isLoadingButton) {
                onClick!();
              }
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (prefixSvgIcon != null && prefixSvgIcon.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: SvgPicture.asset(
                      prefixSvgIcon,
                      height: prefixIconHeight,
                      colorFilter: prefixIconColor != null ? ColorFilter.mode(
                        prefixIconColor,
                        BlendMode.srcIn,
                      ) : null,
                    ),
                  ),
                Visibility(
                  visible: prefixIcon != null,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Icon(
                      prefixIcon,
                      color: titleColor ?? AppColor.white
                    ),
                  ),
                ),
                Text(
                  title,
                  style: titleStyle ?? SharedWidgets.textStyleSemiBold().copyWith(
                    color: titleColor ?? AppColor.white,
                    fontSize: textSize ?? 18,
                    fontWeight: fontWeight,
                  ),
                ),
                /*textSemiBold(
                  text: title,
                  textColor: titleColor ?? AppColor.white,
                  textSize: textSize ?? 16,
                  fontWeight: fontWeight,
                ),*/
                if (suffixSvgIcon != null && suffixSvgIcon.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: SvgPicture.asset(
                      suffixSvgIcon,
                      // colorFilter: ColorFilter.mode(titleColor ?? AppColor.white, BlendMode.srcIn),
                    ),
                  ),
                Visibility(
                  visible: suffixIcon != null,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: Icon(suffixIcon, color: titleColor ?? AppColor.white),
                  ),
                ),
              ],
            ),
          ),
          child: Center(
            child: SizedBox(
              width: processIndicatorWidth ?? 30,
              height: processIndicatorHeight ?? 30,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: titleColor ?? AppColor.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Widget customButton({
    required String title,
    required Function() onClick,
    double? borderRadius,
    Color? buttonColor,
    Color? titleColor,
    Color? borderColor,
    Widget? icon,
    double? textSize,
    FontWeight? fontWeight,
  }) {
    return GestureDetector(
      onTap: () {
        onClick();
      },
      child: Container(
        // height: 30,
        // width: 90,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: buttonColor ?? AppColor.primaryColor,
          borderRadius: BorderRadius.circular(borderRadius ?? 8.0),
          border: Border.all(
            color: borderColor ?? AppColor.primaryColor,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: SharedWidgets.textMedium(
            text: title,
            fontWeight: fontWeight ?? FontWeight.w700,
            textSize: textSize ?? 16,
            textColor: titleColor ?? AppColor.textBlack,
          ),
        ),
      ),
    );
  }

  static Widget svgIconButton({
    required String icon,
    double? height,
    double? width,
    double leftPadding = 8,
    double rightPadding = 8,
    double topPadding = 8,
    double bottomPadding = 8,
    Color? iconColor,
    Function()? onClick,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => onClick != null ? onClick() : null,
        child: Container(
          padding: EdgeInsets.only(
            left: leftPadding,
            right: rightPadding,
            top: topPadding,
            bottom: bottomPadding,
          ),
          child: SvgPicture.asset(
            icon,
            height: height ?? 20,
            width: width ?? 20,
            colorFilter: iconColor != null
                ? ColorFilter.mode(iconColor, BlendMode.srcIn)
                : null,
          ),
        ),
      ),
    );
  }

  static Widget circleSvgBtn({
    required String icon,
    required Function() onTap,
    bool showBadge = false,
    Color? badgeColor,
    Color? backgroundColor,
    Color? iconColor,
    Color? borderColor,
    EdgeInsets? iconPadding,
    double? iconHeight,
    double? iconWidth,
    Offset? badgeOffset,
  }) {
    return Material(
      shape: const CircleBorder(),
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        splashColor: Colors.white.withOpacity(0.2), // optional
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              padding: iconPadding ?? const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: backgroundColor ?? AppColor.textGray.withValues(alpha: 0.2),
                border: borderColor != null
                    ? Border.all(color: borderColor)
                    : null,
              ),
              child: SvgPicture.asset(
                icon,
                height: iconHeight ?? 20,
                width: iconWidth ?? 20,
                color: iconColor,
                // colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
              ),
            ),
            if (showBadge)
              Positioned(
                top: badgeOffset?.dy ?? 4,
                right: badgeOffset?.dx ?? 4,
                child: Container(
                  height: 8,
                  width: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: badgeColor ?? AppColor.primaryColor,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static Widget appBarNotificationBtn({required Function() onTap}) {
    return circleSvgBtn(
      icon: AppIcons.icNotification,
      iconHeight: 18,
      iconWidth: 18,
      iconPadding: EdgeInsets.all(8),
      borderColor: Colors.transparent,
      // backgroundColor: AppColor.textGray.withValues(alpha: 0.3),
      badgeOffset: Offset(7, 6),
      showBadge: false,
      badgeColor: AppColor.red,
      onTap: onTap,
    );
  }

  static Widget commonTextButton({
    required String title,
    required Function() onClick,
    double? borderRadius,
    Color? buttonColor,
    Color? titleColor,
    Color? textDecorationColor,
    double? titleSize,
    FontWeight? fontWeight,
    TextDecoration? textDecoration,
  }) {
    return TextButton(
      onPressed: () {
        onClick();
      },
      child: SharedWidgets.textSemiBold(
        text: title,
        textSize: titleSize ?? 14,
        textColor: titleColor ?? AppColor.primaryColor,
        fontWeight: fontWeight,
        textDecoration: textDecoration,
        textDecorationColor: textDecorationColor,
      ),
    );
  }


  /// Dropdowns

  static Widget genericDropDown<T>({
    required List<T> itemList,
    required T selectedItem,
    required void Function({T? selected}) onSelectItem,
    required String Function(T) getLabel,
    bool Function(T, T)? isEqual,
    double horizontalPadding = 15,
    double? width,
    double? selectedLabelWidth,
    Color? borderColor,
    Color? backGroundColor,
    TextStyle? selectedItemTextStyle,
    EdgeInsets? iconPadding,
    double? iconSize,
    bool isEnabled = true,
    bool disableSearch = false,
  }) {
    ValueNotifier<T> vnSelected = ValueNotifier(selectedItem);
    TextEditingController searchController = TextEditingController();

    Widget dropdown = ValueListenableBuilder<T>(
      valueListenable: vnSelected,
      builder: (context, value, child) {
        return DropdownButton2<T>(
          isDense: true,
          isExpanded: true,
          value: vnSelected.value,
          // style: SharedWidgets.textStyleRegular(
          //   textColor: AppColor.red,
          //   textSize: 14,
          // ),
          items: itemList.map((e) => DropdownMenuItem<T>(
              value: e,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SharedWidgets.textMedium(
                    text: getLabel(e),
                    textColor: (isEqual?.call(vnSelected.value, e) ?? vnSelected.value == e)
                        ? AppColor.primaryColor
                        : AppColor.textWhite,
                  ),
                  Visibility(
                    visible: isEqual?.call(vnSelected.value, e) ?? vnSelected.value == e,
                    child: Padding(
                      padding: EdgeInsets.only(right: 20.0),
                      child: Icon(Icons.done_rounded, color: AppColor.primaryColor),
                    ),
                  ),
                ],
              ),
            ),
          ).toList(),
          iconStyleData: IconStyleData(
            icon: Padding(
              padding: iconPadding ?? EdgeInsets.only(top: 4.0),
              child: Visibility(
                visible: isEnabled,
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColor.white.withValues(alpha: 0.8),
                  size: iconSize ?? 30,
                ),
              ),
            ),
          ),
          buttonStyleData: ButtonStyleData(
            height: 53,
            width: width,
            padding: const EdgeInsets.fromLTRB(8, 2, 2, 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: backGroundColor ?? AppColor.appBgColor,
              border: Border.all(
                color: borderColor ?? AppColor.bdrEtColor,
              ),
            ),
          ),
          dropdownStyleData: DropdownStyleData(
            maxHeight: 250,
            width: Get.width * 0.92,
            offset: const Offset(0, 0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AppColor.appBgColor,
              border: Border.all(
                color: AppColor.bdrGrayColor,
                width: 0.5
              ),
            ),
          ),
          menuItemStyleData: const MenuItemStyleData(
            padding: EdgeInsets.fromLTRB(18, 2, 8, 2),
            height: 35,
          ),
          selectedItemBuilder: (context) {
            return itemList.map((e) => Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: SizedBox(
                  width: selectedLabelWidth ?? (getLabel(e).length <= 7 ? 50 : 70),
                  child: Text(
                    getLabel(e),
                    style: selectedItemTextStyle ?? textStyleMedium(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ).toList();
          },
          dropdownSearchData: disableSearch ? null : DropdownSearchData(
            searchController: searchController,
            searchInnerWidgetHeight: 55,
            searchInnerWidget: Container(
              height: 55,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: TextFormField(
                expands: true,
                maxLines: null,
                controller: searchController,
                style: SharedWidgets.textStyleMedium(textSize: 14),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  filled: true,
                  fillColor: AppColor.appBgColor,
                  hintText: 'Search...',
                  hintStyle: SharedWidgets.textStyleMedium(
                    textSize: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(AppDimensions.etRadius)),
                    borderSide: BorderSide(color: AppColor.bdrEtColor, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(AppDimensions.etRadius)),
                    borderSide: BorderSide(color: AppColor.bdrEtColor, width: 1),
                  ),
                ),
              ),
            ),
            searchMatchFn: (item, searchValue) {
              return getLabel(item.value as T).toLowerCase().contains(searchValue.toLowerCase());
            },
          ),
          underline: const SizedBox(),
          onMenuStateChange: (isOpen) {
            if (!isOpen) searchController.clear();
          },
          onChanged: (value) {
            vnSelected.value = value as T;
            onSelectItem(selected: value);
          },
        );
      },
    );

    Widget wrappedDropdown = IgnorePointer(
      ignoring: !isEnabled,
      child: dropdown,
    );

    return width != null ? SizedBox(width: width, child: wrappedDropdown) : Expanded(child: wrappedDropdown);
  }


  /// Progress Indicator

  static Widget commonCircularIndicator({double? strokeWidth, Color? color}) {
    return CircularProgressIndicator(
      color: color ?? AppColor.primaryColor,
      strokeWidth: strokeWidth ?? 4,
    );
  }

  static void openProgressDialog({
    required BuildContext context,
    bool isDismissFromBack = true,
  }) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) => WillPopScope(
        onWillPop: () async => isDismissFromBack,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
          backgroundColor: Colors.grey[800],
          content: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              commonCircularIndicator(),
              const SizedBox(width: 20),
              SharedWidgets.textMedium(
                text: "Please wait...",
                textColor: AppColor.textWhite,
              ),
            ],
          ),
        ),
      ),
    );
  }


  /// Horizontal Divider
  static Widget horizontalDivider({
    double horPadding = 0,
    double verPadding = 0.0,
    Color? dividerColor,
    double height = 1
  }) {
    return Padding(
      padding:
      EdgeInsets.symmetric(horizontal: horPadding, vertical: verPadding),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: dividerColor ?? AppColor.white.withValues(alpha: 0.3),
        ),
      ),
    );
  }


  static Widget otpLayout({
    int otpLength = 6,
    TextEditingController? controller,
    FocusNode? focusNode,
    Function(String otp)? onSubmit,
    Function(String otp)? onComplete,
    Function({String? value})? onCheckValidation,
  }) {
    final defaultPinTheme = PinTheme(
      width: 60,
      height: 60,
      textStyle: SharedWidgets.textStyleSemiBold(textSize: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        color: AppColor.lightGray.withValues(alpha: 0.1)
      ),
    );
    return Pinput(
      controller: controller,
      focusNode: focusNode,
      length: otpLength,
      autofocus: true,
      enableSuggestions: false,
      autofillHints: const [],
      defaultPinTheme: defaultPinTheme,
      separatorBuilder: (index) => const SizedBox(width: 15),
      cursor: Container(
        height: 35,
        width: 1,
        color: AppColor.primaryColor,
      ),
      focusedPinTheme: defaultPinTheme.copyDecorationWith(
        border: Border.all(color: AppColor.primaryColor),
        borderRadius: BorderRadius.circular(5),
        color: AppColor.lightGray.withValues(alpha: 0.1)
      ),
      submittedPinTheme: defaultPinTheme.copyWith(
        decoration: defaultPinTheme.decoration?.copyWith(

        ),
      ),
      errorPinTheme: defaultPinTheme.copyWith(
        textStyle: SharedWidgets.textStyleRegular(textColor: AppColor.red),
        decoration: BoxDecoration(
          border: Border.all(color: AppColor.red),
          borderRadius: BorderRadius.circular(5),
          color: AppColor.lightGray.withValues(alpha: 0.1)
        ),
      ),
      pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
      showCursor: true,
      validator: (value) {
        if(onCheckValidation != null){
          return onCheckValidation(value: value);
        } else {
          return null;
        }
      },
      onCompleted: (pin) {
        if (onComplete != null) {
          onComplete(pin);
        }
      },
      onSubmitted: (value) {
        if(onSubmit != null) {
          onSubmit(value);
        }
      },
    );
  }

  static Widget selectExchangeButton({
    required BuildContext context,
    required Function({ExchangeListResponse? selectedExchange}) onSelectExchange,
    AlertListResponse? priceAlertData,
    ExchangeListResponse? selectedExchange,
  }) {
    return Container(
      height: 43,
      constraints: BoxConstraints(maxWidth: 100),
      decoration: BoxDecoration(
          color: AppColor.cardColor,
          borderRadius: BorderRadius.circular(20)
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            showSelectExchangeBottomSheet(
              context: context,
              selectedExchange: selectedExchange,
              priceAlertData: priceAlertData,
              onSelectExchange: ({selectedExchange}) {
                onSelectExchange(selectedExchange: selectedExchange);
              },
            );
          },
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: SharedWidgets.textMedium(
                    text: selectedExchange?.displayName ?? '',
                    textSize: 14,
                  ),
                ),
                const SizedBox(width: 5),
                Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColor.white.withValues(alpha: 0.7),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void showSelectExchangeBottomSheet({
    required BuildContext context,
    required Function({ExchangeListResponse? selectedExchange}) onSelectExchange,
    AlertListResponse? priceAlertData,
    ExchangeListResponse? selectedExchange,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: AppColor.appBgColor,
      isDismissible: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      builder: (context) {
        return SelectExchangeBottomSheet(
          selectedExchange: selectedExchange,
          onSelectExchange: ({selectedExchange}) {
            onSelectExchange(selectedExchange: selectedExchange);
          },
        );
      },
    );
  }

  static void showSelectScannerBottomSheet({
    required BuildContext context,
    required Function({Scanners? selectedScanner}) onSelectScanner,
    Scanners? selectedScanner,
    bool? isCandleStick,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      // isDismissible: false,
      backgroundColor: AppColor.appBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      builder: (context) {
        return SelectScannerBottomSheet(
          selectedScanner: selectedScanner,
          isCandleStick: isCandleStick,
          onSelectScanner: ({selectedScanner}) {
            onSelectScanner(selectedScanner: selectedScanner);
          },
        );
      },
    );
  }

  static void permissionAskDialog({
    required BuildContext context,
    String title = "",
    required String msg,
    String? positiveBtn = 'Ok',
    // String? negativeBtn = 'Cancel',
    Color? btnTextColor,
    FontWeight? btnTextWeight,
    // Function()? onNegativeClick,
    Function()? onPositiveClick,
    bool isDismissible = true,
    bool isDismissFromBack = true,
    bool isBtnDividerVisible = true
  }) {
    showDialog(
      barrierDismissible: isDismissible,
      context: context,
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => isDismissFromBack,
          child: Dialog(
            insetPadding: const EdgeInsets.all(25),
            backgroundColor: AppColor.appBgColor,
            surfaceTintColor: AppColor.appBgColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                //TODO: Title
                Padding(
                  padding: const EdgeInsets.only(
                    left: 15.0,
                    right: 15.0,
                    top: 15.0,
                  ),
                  child: SharedWidgets.textSemiBold(
                    text: title,
                    textSize: 18,
                  ),
                ),

                //TODO: Msg
                Padding(
                  padding: const EdgeInsets.fromLTRB(15.0, 10.0, 15.0, 16.0),
                  child: Text(
                    msg,
                    textAlign: TextAlign.center,
                    style: SharedWidgets.textStyleMedium(
                      textColor: AppColor.textGray,
                      textSize: 14,
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    horizontalDivider(),
                    //TODO: Ok
                    InkWell(
                      borderRadius: const BorderRadius.only(
                        bottomRight: Radius.circular(10),
                        bottomLeft: Radius.circular(10),
                      ),
                      onTap: () {
                        onPositiveClick!();
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Center(
                          child: SharedWidgets.textSemiBold(
                            text: positiveBtn.toString(),
                            textColor: btnTextColor,
                            textSize: 16,
                            fontWeight: btnTextWeight,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  static void showRewardAdConfirmationDialog({
    required BuildContext context,
    required String title,
    required String message,
    required VoidCallback onConfirmed,
  }) async {
    return showDialog(
      context: context,
      barrierDismissible: false, // Don't dismiss by tapping outside
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 20, horizontal: 10),
            decoration: BoxDecoration(
              color: AppColor.bottomSheetBackColor,
              borderRadius: BorderRadius.circular(15)
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: textStyleSemiBold(
                      textSize: 15
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: textStyleRegular(
                    textSize: 15
                  ),
                ),
                const SizedBox(height: 30),
                Row(
                  children: [
                    Expanded(
                      child: commonButton(
                        title: 'No',
                        buttonColor: Colors.transparent,
                        titleColor: AppColor.red,
                        textSize: 15,
                        onClick: () {
                          Get.back();
                          // Callback for showing rewarded ad
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: commonButton(
                        title: 'Show Ads',
                        prefixSvgIcon: AppIcons.icAd,
                        textSize: 15,
                        onClick: () {
                          Navigator.of(context).pop(); // Close dialog
                          onConfirmed(); // Callback for showing rewarded ad
                        },
                      )
                    )
                  ],
                )
              ],
            ),
          ),
          /*title: Text(title),
          content: Text(message),
          actions: [
            commonTextButton(
              title: 'No',
              onClick: () {
                Get.back();
              },
            ),
            commonButton(
              title: 'Show Ads',
              prefixSvgIcon: AppIcons.icAd,
              onClick: () {
                Navigator.of(context).pop(); // Close dialog
                onConfirmed(); // Callback for showing rewarded ad
              },
            )
          ],*/
        );
      },
    );
  }

  static void showSubscriptionExpiryDialog({
    required BuildContext context,
    required String title,
    required String message,
    required VoidCallback onConfirmed,
  }) async {
    return showDialog(
      context: context,
      barrierDismissible: false, // Don't dismiss by tapping outside
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 20, horizontal: 10),
            decoration: BoxDecoration(
                color: AppColor.bottomSheetBackColor,
                borderRadius: BorderRadius.circular(15)
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Your subscription expires in few days!',
                  textAlign: TextAlign.center,
                  style: textStyleSemiBold(
                      textSize: 20
                  ),
                ),
                const SizedBox(height: 30),
                Row(
                  children: [
                    Expanded(
                      child: commonButton(
                        title: 'No',
                        buttonColor: Colors.transparent,
                        titleColor: AppColor.red,
                        textSize: 15,
                        onClick: () {
                          Get.back();
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                        child: commonButton(
                          title: 'Renew Now',
                          textSize: 15,
                          onClick: () {
                            Get.back();
                            Get.to(() => PurchaseSubscriptionScreen());
                          },
                        )
                    )
                  ],
                )
              ],
            ),
          ),
          /*title: Text(title),
          content: Text(message),
          actions: [
            commonTextButton(
              title: 'No',
              onClick: () {
                Get.back();
              },
            ),
            commonButton(
              title: 'Show Ads',
              prefixSvgIcon: AppIcons.icAd,
              onClick: () {
                Navigator.of(context).pop(); // Close dialog
                onConfirmed(); // Callback for showing rewarded ad
              },
            )
          ],*/
        );
      },
    );
  }

  /*static CandlestickStyle candleChartStyle(CandlestickSpot spot) {
    final isBullish = spot.close >= spot.open;
    final color = isBullish ? AppColor.candleGreen : AppColor.candleRed;
    return CandlestickStyle(
        lineColor: color,
        lineWidth: 1,
        bodyStrokeColor: color,
        bodyStrokeWidth: 7,
        bodyFillColor: color,
        bodyWidth: 1,
        bodyRadius: 0
    );
  }*/

  static Widget candleChart({required List<CandleChartData> candleList}){
    List<KLineEntity> chartData = [];

    // stockData.lastCandles?.reversedList
    for(CandleChartData chart in candleList){
      chartData.add(KLineEntity.fromCustom(
        close: chart.close?.toDouble() ?? 0,
        high: chart.high?.toDouble() ?? 0,
        low: chart.low?.toDouble() ?? 0,
        open: chart.open?.toDouble() ?? 0,
        time: DateTime.parse(chart.time ?? "").millisecondsSinceEpoch,
        vol: 0,
        // isActive: chart.isActive ?? false,
        // activeTradeValue: chart.activeValue,
      ));
    }



    ChartStyle style = ChartStyle()
      ..gridRows = 8
      ..gridColumns = 5
      ..bottomPadding = 35
      ..nowPriceLineSpan = 2
      ..candleWidth = 8.5
    ;
    ChartColors chartColor = ChartColors()
      ..defaultTextColor = AppColor.white
      ..upColor = AppColor.candleGreen
      ..dnColor = AppColor.candleRed
      ..bgColor = [AppColor.appBgColor,AppColor.appBgColor]
    // ..nowPriceDnColor = AppColors.textRed
        ;
    return KChartWidget(chartData,style,chartColor,
      isTrendLine: false,
      volHidden: true,
      secondaryState: SecondaryState.NONE,
      verticalTextAlignment: VerticalTextAlignment.right,
      xFrontPadding: 0,
      isTapShowInfoDialog: false,
      showNowPrice: false,
    );
  }

}