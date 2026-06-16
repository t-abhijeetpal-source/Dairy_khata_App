enum MilkType {
  cow,
  buffalo;

  String toStorage() => name;

  static MilkType fromStorage(String? value) {
    if (value == null || value.isEmpty) return MilkType.cow;
    return MilkType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => MilkType.cow,
    );
  }

  String get displayLabel => switch (this) {
        MilkType.cow => 'Cow',
        MilkType.buffalo => 'Buffalo',
      };
}
