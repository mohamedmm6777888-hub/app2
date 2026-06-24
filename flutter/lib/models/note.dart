class Note {
  final String id;
  String title;
  String content;
  String courseName;
  DateTime createdAt;
  DateTime updatedAt;
  bool pinned;

  Note({
    required this.id, required this.title, this.content = '',
    this.courseName = '', DateTime? createdAt, DateTime? updatedAt,
    this.pinned = false,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id, 'title': title, 'content': content,
    'courseName': courseName, 'pinned': pinned,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: json['id'], title: json['title'],
    content: json['content'] ?? '',
    courseName: json['courseName'] ?? '',
    pinned: json['pinned'] ?? false,
    createdAt: json['createdAt'] != null
        ? DateTime.parse(json['createdAt']) : null,
    updatedAt: json['updatedAt'] != null
        ? DateTime.parse(json['updatedAt']) : null,
  );
}