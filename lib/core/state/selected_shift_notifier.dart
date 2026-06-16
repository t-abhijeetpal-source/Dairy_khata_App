import 'package:flutter/foundation.dart';

import '../../data/models/milk_shift.dart';

class SelectedShiftNotifier extends ChangeNotifier {
  MilkShift _shift = MilkShift.morning;

  MilkShift get shift => _shift;

  set shift(MilkShift value) {
    if (_shift == value) return;
    _shift = value;
    notifyListeners();
  }
}
