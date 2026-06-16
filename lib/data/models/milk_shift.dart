enum MilkShift {
  morning,
  evening;

  String toStorage() => name;

  static MilkShift fromStorage(String? value) {
    if (value == null || value.isEmpty) return MilkShift.morning;
    return MilkShift.values.firstWhere(
      (e) => e.name == value,
      orElse: () => MilkShift.morning,
    );
  }

  String get displayLabel => switch (this) {
        MilkShift.morning => 'Morning',
        MilkShift.evening => 'Evening',
      };
}
