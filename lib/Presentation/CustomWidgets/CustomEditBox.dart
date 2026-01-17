import 'package:css_flutter/Utils/InjectPackageName.dart';

class CustomEditBox extends StatelessWidget {
  TextEditingController? textEditingController;
  List<TextInputFormatter>? inputFormatter;
  TextInputType textInputType;
  TextCapitalization? textCapitalization;
  bool isEnable,isShowSuffixIcon,isShowPrefixIcon,isPassword;
  String? suffixSvgIcon,prefixSvgIcon;
  IconData? suffixIcon,prefixIcon;
  Function()? onSuffixClick;
  Function()? onTap;
  Function({String? value})? onTextChange;
  Function({String? value})? onCheckValidation;
  Function()? onEndLabelClick;
  bool isTextChange;
  String? labelText;
  String? hintText;
  double? labelTextSize;
  Color? labelTextColor;
  double? textSize;
  double? height;
  Color? bgColor;
  Color? suffixColor;
  int? maxLines;
  int? maxLength;
  int? errorMaxLine;
  double? borderRadius;
  Color? borderColor;
  bool readOnly;
  bool autofocus;
  String? staticLabel;
  String? endStaticLabel;
  double? endStaticLabelTextSize;
  Color? endStaticLabelTextColor;
  Color? prefixIconColor;
  Color? staticLabelTextColor;
  double? prefixIconSize;
  FontWeight? staticLabelFontWeight;
  double? staticLabelTextSize;
  Widget? prefix;
  Widget? suffix;
  double? hintTextSize;
  Color? hintTextColor;
  Iterable<String>? autofillHints;
  FloatingLabelBehavior? floatingLabelBehavior;
  EdgeInsets? contentPadding;

  CustomEditBox({super.key,
    this.textEditingController,
    this.inputFormatter,
    this.textInputType = TextInputType.emailAddress,
    this.textCapitalization,
    this.isPassword = false,
    this.isEnable = true,
    this.isShowPrefixIcon = false,
    this.isShowSuffixIcon = false,
    this.suffixIcon,
    this.prefixIcon,
    this.suffixSvgIcon = "",
    this.prefixSvgIcon = "",
    this.onSuffixClick,
    this.onTap,
    this.height,
    this.maxLines = 1,
    this.maxLength,
    this.errorMaxLine = 1,
    this.borderRadius,
    this.borderColor,
    this.labelText,
    this.hintText,
    this.labelTextColor,
    this.hintTextColor,
    this.hintTextSize,
    this.textSize,
    this.bgColor,
    this.suffixColor,
    this.labelTextSize,
    this.onCheckValidation,
    this.onEndLabelClick,
    this.onTextChange,
    this.isTextChange = false,
    this.readOnly = false,
    this.autofocus = false,
    this.staticLabel,
    this.endStaticLabel,
    this.staticLabelTextSize,
    this.endStaticLabelTextSize,
    this.staticLabelFontWeight,
    this.staticLabelTextColor,
    this.endStaticLabelTextColor,
    this.prefixIconColor,
    this.prefixIconSize,
    this.suffix,
    this.prefix,
    this.autofillHints,
    this.floatingLabelBehavior,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if(staticLabel != null && staticLabel!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 5.0),
                child: SharedWidgets.textMedium(
                  text: staticLabel!,
                  textSize: staticLabelTextSize ?? 14,
                  textColor: staticLabelTextColor,
                  fontWeight: staticLabelFontWeight ?? FontWeight.w600,
                ),
              ),
            if(endStaticLabel != null && endStaticLabel!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 5.0),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => onEndLabelClick != null ? onEndLabelClick!() : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      child: SharedWidgets.textMedium(
                        text: endStaticLabel!,
                        textSize: endStaticLabelTextSize ?? 14,
                        textColor: endStaticLabelTextColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        SizedBox(
          height: height,
          child: TextFormField(
            onTap: () => onTap != null ? onTap!() : null,
            controller: textEditingController,
            textCapitalization: textCapitalization ?? TextCapitalization.none,
            inputFormatters: inputFormatter,
            keyboardType: textInputType,
            enabled: isEnable,
            autofocus: autofocus,
            autofillHints: autofillHints,
            style: SharedWidgets.textStyleMedium(
              //textColor: focusNode!.hasFocus ? AppColors.white : AppColors.textMainColor
              textColor: AppColor.textWhite,
              textSize: textSize
            ),
            readOnly: readOnly,
            maxLines: maxLines,
            maxLength: maxLength,
            obscureText: isPassword,
            cursorColor: AppColor.primaryColor,
            decoration: InputDecoration(
              // isDense: true,
              // floatingLabelBehavior: FloatingLabelBehavior.always,
              counterText: '',
              contentPadding: contentPadding ?? const EdgeInsets.symmetric(horizontal: 15.0,vertical: 15.0),
              filled: true,
              fillColor: bgColor ?? AppColor.appBgColor,
              labelText: labelText ?? "",
              hintText: hintText,
              hintStyle: SharedWidgets.textStyleMedium(
                textSize: hintTextSize ?? 14,
                textColor: hintTextColor ?? AppColor.textGray,
              ),
              labelStyle: SharedWidgets.textStyleMedium(
                textSize: labelTextSize ?? 14,
                textColor: labelTextColor ?? AppColor.textGray,
              ),
              errorMaxLines: errorMaxLine,
              floatingLabelBehavior: floatingLabelBehavior ?? FloatingLabelBehavior.always,
              prefixIcon: isShowPrefixIcon ? Visibility(
                visible: prefixSvgIcon!.isEmpty,
                replacement: Container(
                  width: 18,
                  height: 18,
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: SvgPicture.asset(
                    prefixSvgIcon!,
                    width: 18,
                    height: 18,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.only(right: prefix != null ? 10 : 0),
                  child: prefix ?? Icon(prefixIcon,
                    color: prefixIconColor ?? AppColor.lightGray,
                    size: prefixIconSize ?? 24,
                  ),
                ),
              ) : null,
              suffixIcon: isShowSuffixIcon ? InkWell(
                onTap: () => onSuffixClick != null ? onSuffixClick!() : null,
                child: suffix ?? Visibility(
                  visible: suffixSvgIcon!.isEmpty,
                  replacement: Container(
                    width: 18,
                    height: 18,
                    padding: const EdgeInsets.symmetric(vertical: 15.0),
                    child: SvgPicture.asset(suffixSvgIcon!,
                      colorFilter: ColorFilter.mode(suffixColor ?? AppColor.primaryColor, BlendMode.srcIn),
                      width: 18,
                      height: 18,
                    ),
                  ),
                  child: Icon(suffixIcon,
                    color: suffixColor ?? AppColor.primaryColor,
                    size: 24,
                  ),
                ),
              ) : null,

              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(borderRadius ?? AppDimensions.etRadius)),
                borderSide: BorderSide(color: borderColor ?? AppColor.bdrEtColor, width: 1),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(borderRadius ?? AppDimensions.etRadius)),
                borderSide: BorderSide(color: borderColor ?? AppColor.bdrEtColor, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(borderRadius ?? AppDimensions.etRadius)),
                borderSide: BorderSide(color: borderColor ?? AppColor.bdrEtColor, width: 1),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(borderRadius ?? AppDimensions.etRadius)),
                borderSide: BorderSide(color: AppColor.red, width: 1),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(borderRadius ?? AppDimensions.etRadius)),
                borderSide: BorderSide(color: AppColor.red, width: 1),
              ),
            ),
            validator: (value) {
              if(onCheckValidation != null){
                return onCheckValidation!(value: value);
              } else {
                return null;
              }
            },
            onChanged: (value) {
              if(onTextChange != null){
                onTextChange!(value: value);
              }
            },
          ),
        ),
      ],
    );
  }
}

//
class CountryCodeEditBox extends StatelessWidget {
  TextEditingController? textEditingController;
  List<TextInputFormatter>? inputFormatter;
  TextInputType textInputType;
  bool isEnable,isPassword,isCompulsory;
  Function()? onPrefixClick;
  Function({String? value})? onTextChange;
  Function({String? value})? onCheckValidation;
  bool isTextChange;
  String? hintText;
  double? hintTextSize;
  Color? hintTextColor;
  Color? bgColor;
  int? maxLines;

  CountryCodeEditBox({super.key,
    this.textEditingController,
    this.inputFormatter,
    this.textInputType = TextInputType.emailAddress,
    this.isPassword = false,
    this.isCompulsory = false,
    this.isEnable = true,
    this.maxLines = 1,
    this.hintText,
    this.hintTextColor,
    this.bgColor,
    this.hintTextSize,
    this.onCheckValidation,
    this.onTextChange,
    this.isTextChange = false
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: textEditingController,
      inputFormatters: inputFormatter,
      keyboardType: textInputType,
      enabled: isEnable,
      style: SharedWidgets.textStyleMedium(
        //textColor: focusNode!.hasFocus ? AppColors.white : AppColors.textMainColor
        textColor: AppColor.textBlack,
      ),
      maxLines: maxLines,
      obscureText: isPassword,
      cursorColor: AppColor.primaryColor,
      decoration: InputDecoration(
        // isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 15.0,vertical: 15.0),
        // contentPadding: const EdgeInsets.fromLTRB(120,15,15,15),
        filled: true,
        fillColor: bgColor ?? AppColor.white,
        // labelText: hintText ?? "",
        hintText: hintText ?? "",
        hintStyle: TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: hintTextSize ?? 14,
          color: hintTextColor ?? AppColor.textGray,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0,vertical: 8.0),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8,vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColor.bdrGrayColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.network("https://static.vecteezy.com/system/resources/thumbnails/003/206/602/small/flat-indian-official-national-flag-free-vector.jpg",
                  width: 24,
                  height: 15,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: SharedWidgets.textMedium(text: "+91"),
                ),
                const Icon(Icons.keyboard_arrow_down_rounded),

              ],
            ),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(AppDimensions.etRadius)),
          borderSide: BorderSide(color: AppColor.primaryColor, width: 1),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(AppDimensions.etRadius)),
          borderSide: BorderSide(color: AppColor.primaryColor, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(AppDimensions.etRadius)),
          borderSide: BorderSide(color: AppColor.primaryColor, width: 1),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(AppDimensions.etRadius)),
          borderSide: BorderSide(color: AppColor.red, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(AppDimensions.etRadius)),
          borderSide: BorderSide(color: AppColor.red, width: 1),
        ),
      ),
      validator: (value) => onCheckValidation!(value: value),
      onChanged: (value) {
        if(isTextChange){
          onTextChange!(value: value);
        }
      },
    );
  }
}

class CustomCountryEditBox extends StatelessWidget {
  TextEditingController? textEditingController;
  List<TextInputFormatter>? inputFormatter;
  TextInputType textInputType;
  bool isEnable;
  Widget? prefix;
  Widget? suffix;
  Function({String? value})? onTextChange;
  Function({String? value})? onCheckValidation;
  Function()? onEndLabelClick;
  bool isTextChange;
  String? hintText;
  String? staticLabel;
  String? endStaticLabel;
  double? hintTextSize;
  double? staticLabelTextSize;
  double? endStaticLabelTextSize;
  double? borderRadius;
  Color? hintTextColor;
  Color? bgColor;
  Color? borderColor;
  Color? staticLabelTextColor;
  Color? endStaticLabelTextColor;
  int? maxLines;
  bool autoFocus;
  bool readOnly;

  CustomCountryEditBox({super.key,
    this.textEditingController,
    this.inputFormatter,
    this.textInputType = TextInputType.emailAddress,
    this.isEnable = true,
    this.autoFocus = false,
    this.readOnly = false,
    this.prefix,
    this.suffix,
    this.maxLines = 1,
    this.hintText,
    this.staticLabel,
    this.endStaticLabel,
    this.hintTextColor,
    this.staticLabelTextColor,
    this.endStaticLabelTextColor,
    this.bgColor,
    this.borderColor,
    this.hintTextSize,
    this.staticLabelTextSize,
    this.endStaticLabelTextSize,
    this.borderRadius,
    this.onCheckValidation,
    this.onEndLabelClick,
    this.onTextChange,
    this.isTextChange = false
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if(staticLabel != null && staticLabel!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 5.0),
                child: SharedWidgets.textMedium(
                  text: staticLabel!,
                  textSize: staticLabelTextSize ?? 14,
                  textColor: staticLabelTextColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            if(endStaticLabel != null && endStaticLabel!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 5.0),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => onEndLabelClick != null ? onEndLabelClick!() : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      child: SharedWidgets.textMedium(
                        text: endStaticLabel!,
                        textSize: endStaticLabelTextSize ?? 14,
                        textColor: endStaticLabelTextColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        TextFormField(
          controller: textEditingController,
          inputFormatters: inputFormatter,
          keyboardType: textInputType,
          enabled: isEnable,
          autofocus: autoFocus,
          readOnly: readOnly,
          style: SharedWidgets.textStyleMedium(),
          maxLines: maxLines,
          cursorColor: AppColor.primaryColor,
          validator: (value) => onCheckValidation!(value: value),
          onChanged: (value) {
            if(isTextChange){
              onTextChange!(value: value);
            }
          },
          decoration: InputDecoration(
            // isDense: true,
            contentPadding: const EdgeInsets.fromLTRB(10,15,15,15),
            filled: true,
            fillColor: bgColor ?? AppColor.white,
            hintText: hintText ?? "",
            hintStyle: SharedWidgets.textStyleMedium(
              textSize: hintTextSize ?? 14,
              textColor: hintTextColor ?? AppColor.textGray,
            ),
            prefixIcon: prefix,
            suffixIcon: suffix,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(borderRadius ?? AppDimensions.etRadius)),
              borderSide: BorderSide(color: borderColor ?? AppColor.bdrEtColor, width: 1),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(borderRadius ?? AppDimensions.etRadius)),
              borderSide: BorderSide(color: borderColor ?? AppColor.bdrEtColor, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(borderRadius ?? AppDimensions.etRadius)),
              borderSide: BorderSide(color: borderColor ?? AppColor.primaryColor, width: 1),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(borderRadius ?? AppDimensions.etRadius)),
              borderSide: BorderSide(color: AppColor.textRed, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(borderRadius ?? AppDimensions.etRadius)),
              borderSide: BorderSide(color: AppColor.textRed, width: 1),
            ),
          ),
        ),
      ],
    );
  }
}

