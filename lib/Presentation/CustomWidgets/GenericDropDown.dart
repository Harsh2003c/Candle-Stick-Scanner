import 'package:flutter/material.dart';
import 'dart:async';

class GenericDropDown<T extends Object> extends StatelessWidget {

  final String? label;
  final String? hintText;
  final TextEditingValue? currentControllerValue;
  final TextEditingController textController;
  final FocusNode focusNode;
  final String errorMessage;
  final double? rightPadding;
  final double? borderRadius;
  final Color? borderColor;
  final Color? textColor;
  final Color? fillColor;
  final bool showSubString;
  final FutureOr<Iterable<T>> Function(TextEditingValue) optionsBuilder;
  final void Function(T) onSelect;
  final String Function(T) getLabel;
  final String Function(T)? getSubLabel;
  final VoidCallback? onTapOutside;

  const GenericDropDown({
    super.key,
    this.label,
    this.hintText,
    required this.currentControllerValue,
    required this.textController,
    required this.focusNode,
    required this.optionsBuilder,
    required this.onSelect,
    required this.getLabel,
    this.getSubLabel,
    required this.errorMessage,
    this.rightPadding,
    this.borderRadius,
    this.borderColor,
    this.textColor,
    this.fillColor,
    this.showSubString = false,
    this.onTapOutside,
  });

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<T>(
      optionsBuilder: optionsBuilder,
      initialValue: currentControllerValue,
      textEditingController: textController,
      focusNode: focusNode,
      displayStringForOption: getLabel,
      fieldViewBuilder: (
          context,
          textEditingController,
          focusNode,
          onFieldSubmitted,
          ) {
        return TextFormField(
          controller: textEditingController,
          focusNode: focusNode,
          style: TextStyle(color: textColor ?? Colors.black, fontSize: 15),
          cursorColor: Theme.of(context).primaryColor,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            filled: true,
            fillColor: fillColor ?? Colors.white,
            // labelText: label,
            hintText: hintText,
            hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
            labelStyle: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? 12),
              borderSide: BorderSide(color: borderColor ?? Colors.grey.shade400),
            ),
          ),
          onTapOutside: (_) => onTapOutside?.call(),
          onFieldSubmitted: (_) => onFieldSubmitted(),
          validator: (value) {
            if (value == null || value.trim().isEmpty) return errorMessage;
            return null;
          },
        );
      },
      optionsViewBuilder: (context, onSelected, optionsList) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            color: Colors.transparent,
            child: Padding(
              padding: EdgeInsets.only(right: rightPadding ?? 0.0),
              child: Container(
                height: optionsList.length < 5 ? optionsList.length * 48.0 : 240.0,
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    )
                  ],
                ),
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  itemCount: optionsList.length,
                  separatorBuilder: (_, __) => Divider(height: 10, color: Colors.grey.shade200),
                  itemBuilder: (context, index) {
                    final item = optionsList.elementAt(index);
                    return InkWell(
                      onTap: () {
                        FocusScope.of(context).unfocus();
                        onSelected(item);
                        onSelect(item);
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          showSubString && getSubLabel != null
                              ? '${getLabel(item)} ${getSubLabel!(item)}'
                              : getLabel(item),
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
