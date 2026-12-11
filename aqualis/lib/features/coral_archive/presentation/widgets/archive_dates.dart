import 'package:flutter/material.dart';

final archiveFirstDate = DateTime(1900);
final archiveLastDate = DateTime(2100, 12, 31);

DateTime archivePickerDate(DateTime date) {
  final local = DateUtils.dateOnly(date.toLocal());
  if (local.isBefore(archiveFirstDate)) return archiveFirstDate;
  if (local.isAfter(archiveLastDate)) return archiveLastDate;
  return local;
}
