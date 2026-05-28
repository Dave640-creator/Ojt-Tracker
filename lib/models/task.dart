class Task {
  final int? id;
  final String title;
  final String description;
  final String dateStr;
  final double hours;
  final String? attachmentPath; // NEW: photo or file path

  Task({
    this.id,
    required this.title,
    this.description = '',
    required this.dateStr,
    this.hours = 0,
    this.attachmentPath,
  });

  DateTime get date {
    try {
      return DateTime.parse(dateStr);
    } catch (_) {
      return DateTime.now();
    }
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'description': description,
        'dateStr': dateStr,
        'hours': hours,
        'attachmentPath': attachmentPath,
      };

  factory Task.fromMap(Map<String, dynamic> m) => Task(
        id: m['id'] as int?,
        title: m['title'] ?? '',
        description: m['description'] ?? '',
        dateStr: m['dateStr'] ?? DateTime.now().toString().split(' ')[0],
        hours: (m['hours'] as num?)?.toDouble() ?? 0,
        attachmentPath: m['attachmentPath'] as String?,
      );

  Task copyWith({
    int? id,
    String? title,
    String? description,
    String? dateStr,
    double? hours,
    String? attachmentPath,
    bool clearAttachment = false,
  }) =>
      Task(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        dateStr: dateStr ?? this.dateStr,
        hours: hours ?? this.hours,
        attachmentPath:
            clearAttachment ? null : (attachmentPath ?? this.attachmentPath),
      );
}
