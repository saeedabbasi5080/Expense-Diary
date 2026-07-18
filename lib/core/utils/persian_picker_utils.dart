import 'package:flutter/material.dart';
import 'package:kharjam/core/constants/app_strings.dart';
import 'package:kharjam/core/theme/app_ui_colors.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';

abstract final class PersianPickerUtils {
  static final _firstDate = Jalali(1380, 1, 1);

  static Future<Jalali?> showDatePicker(
    BuildContext context, {
    required Jalali initialDate,
    Jalali? lastDate,
    String? helpText,
  }) {
    final now = Jalali.now();
    return showPersianDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: _firstDate,
      lastDate: lastDate ?? now,
      helpText: helpText ?? AppStrings.date,
      cancelText: AppStrings.cancel,
      confirmText: AppStrings.confirm,
      builder: _themeBuilder,
    );
  }

  static Future<JalaliRange?> showDateRangePicker(
    BuildContext context, {
    JalaliRange? initialDateRange,
    String? helpText,
  }) {
    final now = Jalali.now();
    return showPersianDateRangePicker(
      context: context,
      initialDate: now,
      firstDate: _firstDate,
      lastDate: now,
      initialDateRange: initialDateRange,
      helpText: helpText ?? AppStrings.customRange,
      cancelText: AppStrings.cancel,
      confirmText: AppStrings.confirm,
      saveText: AppStrings.confirm,
      fieldStartLabelText: AppStrings.fromDate,
      fieldEndLabelText: AppStrings.toDate,
      builder: _themeBuilder,
    );
  }

  static Widget _themeBuilder(BuildContext context, Widget? child) {
    if (child == null) return const SizedBox.shrink();

    final ui = context.ui;
    final scheme = Theme.of(context).colorScheme;

    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: scheme.copyWith(
          primary: ui.primary,
          onPrimary: ui.onPrimary,
          surface: ui.surface,
          onSurface: ui.foreground,
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: ui.surface,
          surfaceTintColor: Colors.transparent,
        ),
        datePickerTheme: DatePickerThemeData(
          backgroundColor: ui.surface,
          headerBackgroundColor: ui.primary,
          headerForegroundColor: ui.onPrimary,
          dayForegroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return ui.onPrimary;
            return ui.foreground;
          }),
          dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return ui.primary;
            return Colors.transparent;
          }),
          rangeSelectionBackgroundColor: ui.primarySoft,
          todayForegroundColor: WidgetStateProperty.all(ui.primary),
          todayBackgroundColor: WidgetStateProperty.all(Colors.transparent),
          yearForegroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return ui.onPrimary;
            return ui.foreground;
          }),
          yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return ui.primary;
            return Colors.transparent;
          }),
        ),
      ),
      child: child,
    );
  }
}
