class KnowledgePoint {
  final String id;
  String title;
  String content;
  String courseName;
  bool completed;
  DateTime createdAt;

  KnowledgePoint({
    required this.id,
    required this.title,
    this.content = '',
    this.courseName = '',
    this.completed = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id, 'title': title, 'content': content,
    'courseName': courseName, 'completed': completed,
    'createdAt': createdAt.toIso8601String(),
  };

  factory KnowledgePoint.fromJson(Map<String, dynamic> json) => KnowledgePoint(
    id: json['id'], title: json['title'],
    content: json['content'] ?? '',
    courseName: json['courseName'] ?? '',
    completed: json['completed'] ?? false,
    createdAt: json['createdAt'] != null
        ? DateTime.parse(json['createdAt']) : null,
  );
}