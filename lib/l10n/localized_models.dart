import 'package:flutter/widgets.dart';

import '../data/models/milk_shift.dart';
import '../data/models/milk_type.dart';
import 'app_localizations.dart';

String localizedShiftLabel(MilkShift shift, BuildContext context) {
  final l = AppLocalizations.of(context)!;
  return switch (shift) {
    MilkShift.morning => l.shiftMorning,
    MilkShift.evening => l.shiftEvening,
  };
}

String localizedMilkTypeLabel(MilkType type, BuildContext context) {
  final l = AppLocalizations.of(context)!;
  return switch (type) {
    MilkType.cow => l.milkCow,
    MilkType.buffalo => l.milkBuffalo,
  };
}
