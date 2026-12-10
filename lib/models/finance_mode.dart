enum FinanceMode {
  daily,
  business,
  study;

  String get key => name;

  static FinanceMode fromKey(String? key) {
    return FinanceMode.values.firstWhere(
      (mode) => mode.name == key,
      orElse: () => FinanceMode.daily,
    );
  }
}
