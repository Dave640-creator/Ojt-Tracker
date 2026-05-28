class ActivityLog {
  final int? id;
  final DateTime timeIn;
  final DateTime? timeOut;
  final double hoursRendered;

  ActivityLog({
    this.id,
    required this.timeIn,
    this.timeOut,
    this.hoursRendered = 0,
  });

  bool get isActive => timeOut == null;

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'timeIn': timeIn.toIso8601String(),
        'timeOut': timeOut?.toIso8601String(),
        'hoursRendered': hoursRendered,
      };

  factory ActivityLog.fromMap(Map<String, dynamic> m) => ActivityLog(
        id: m['id'] as int?,
        timeIn: DateTime.parse(m['timeIn']),
        timeOut: m['timeOut'] != null ? DateTime.parse(m['timeOut']) : null,
        hoursRendered: (m['hoursRendered'] as num?)?.toDouble() ?? 0,
      );

  ActivityLog copyWith({
    int? id,
    DateTime? timeIn,
    DateTime? timeOut,
    double? hoursRendered,
  }) =>
      ActivityLog(
        id: id ?? this.id,
        timeIn: timeIn ?? this.timeIn,
        timeOut: timeOut ?? this.timeOut,
        hoursRendered: hoursRendered ?? this.hoursRendered,
      );
}
