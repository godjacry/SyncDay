enum DayStatus {
  off(0, 'Выходной', '🟢', 'Выходной', true),
  day(1, 'Дневная смена', '☀️', 'Рабочий день', false),
  night(2, 'Ночная смена', '🌙', 'Ночная смена', false),
  recovery(3, 'Отсыпной', '😴', 'Отсыпной', true);

  const DayStatus(this.code, this.label, this.emoji, this.sheetLabel, this.isFree);

  final int code;
  final String label;
  final String emoji;
  final String sheetLabel;
  final bool isFree;

  static DayStatus fromCode(int code) {
    return DayStatus.values.firstWhere(
      (status) => status.code == code,
      orElse: () => DayStatus.off,
    );
  }
}
