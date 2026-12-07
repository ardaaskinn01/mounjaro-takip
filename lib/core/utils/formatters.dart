import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Virgül veya nokta ile girilen ondalık sayıları güvenli şekilde double'a çevirir.
double? parseDecimalTr(String? raw) {
  if (raw == null) return null;
  final normalized = raw.trim().replaceAll(',', '.');
  if (normalized.isEmpty) return null;
  return double.tryParse(normalized);
}

String formatDecimal(double value, {int decimals = 1}) {
  final fixed = value.toStringAsFixed(decimals);
  return fixed.endsWith('.0') && decimals == 1
      ? fixed.substring(0, fixed.length - 2).replaceAll('.', ',')
      : fixed.replaceAll('.', ',');
}

String formatDoseMg(double doseMg) {
  return '${formatDecimal(doseMg)} mg';
}

String formatDateTr(DateTime date) {
  return DateFormat('d MMMM y', 'tr_TR').format(date);
}

String formatFullDateWithDayTr(DateTime date) {
  return DateFormat('d MMMM y, EEEE', 'tr_TR').format(date);
}

String formatMonthYearTr(DateTime date) {
  final raw = DateFormat('MMMM y', 'tr_TR').format(date);
  if (raw.isEmpty) return raw;
  return '${raw[0].toUpperCase()}${raw.substring(1)}';
}

String formatShortDateTr(DateTime date) {
  return DateFormat('d MMM y', 'tr_TR').format(date);
}

String formatDateTimeTr(DateTime date) {
  return DateFormat('d MMM y, HH:mm', 'tr_TR').format(date);
}

String formatTimeHm(int hour, int minute) {
  final h = hour.toString().padLeft(2, '0');
  final m = minute.toString().padLeft(2, '0');
  return '$h:$m';
}

String weekdayNameTr(int weekday) {
  const names = {
    DateTime.monday: 'Pazartesi',
    DateTime.tuesday: 'Salı',
    DateTime.wednesday: 'Çarşamba',
    DateTime.thursday: 'Perşembe',
    DateTime.friday: 'Cuma',
    DateTime.saturday: 'Cumartesi',
    DateTime.sunday: 'Pazar',
  };
  return names[weekday] ?? 'Pazar';
}

String timeOfDayLabel(TimeOfDay time) => formatTimeHm(time.hour, time.minute);
