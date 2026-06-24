class Exam {
  final String id;
  String name;
  String courseName;
  DateTime date;
  String examType; // midterm, final, quiz, practical, other
  String note;
  bool notificationEnabled;
  DateTime? notificationTime;
  bool completed;

  Exam({
    required this.id,
    required this.name,
    this.courseName = '',
    required this.date,
    this.examType = 'final',
    this.note = '',
    this.notificationEnabled = false,
    this.notificationTime,
    this.completed = false,
  });

  int get daysRemaining {
    final now = DateTime.now();
    return date.difference(DateTime(now.year, now.month, now.day)).inDays;
  }

  String get remainingText {
    final d = daysRemaining;
    if (d < 0) return '已过${-d}天';
    if (d == 0) return '今天考试';
    if (d == 1) return '明天考试';
    return '$d天后';
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'courseName': courseName,
    'date': date.toIso8601String(), 'examType': examType,
    'note': note, 'notificationEnabled': notificationEnabled,
    'notificationTime': notificationTime?.toIso8601String(),
    'completed': completed,
  };

  factory Exam.fromJson(Map<String, dynamic> json) => Exam(
    id: json['id'], name: json['name'],
    courseName: json['courseName'] ?? '',
    date: DateTime.parse(json['date']),
    examType: json['examType'] ?? 'final',
    note: json['note'] ?? '',
    notificationEnabled: json['notificationEnabled'] ?? false,
    notificationTime: json['notificationTime'] != null
        ? DateTime.parse(json['notificationTime'])
        : null,
    completed: json['completed'] ?? false,
  );
}