class AttendanceModel {
  const AttendanceModel({
    required this.presentDays,
    required this.totalDays,
    required this.monthLabel,
  });

  final int presentDays;
  final int totalDays;
  final String monthLabel;

  double get percentage => totalDays == 0 ? 0 : presentDays / totalDays * 100;

  factory AttendanceModel.fromMap(Map<String, Object?> map) {
    return AttendanceModel(
      presentDays: map['presentDays'] as int? ?? 0,
      totalDays: map['totalDays'] as int? ?? 0,
      monthLabel: map['monthLabel'] as String? ?? 'This term',
    );
  }
}
