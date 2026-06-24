class Course {
  final String id;
  String name;
  String teacher;
  String semester;
  int credit;
  String color;

  Course({
    required this.id,
    required this.name,
    this.teacher = '',
    this.semester = '',
    this.credit = 3,
    this.color = '#2563EB',
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'teacher': teacher,
    'semester': semester, 'credit': credit, 'color': color,
  };

  factory Course.fromJson(Map<String, dynamic> json) => Course(
    id: json['id'], name: json['name'],
    teacher: json['teacher'] ?? '',
    semester: json['semester'] ?? '',
    credit: json['credit'] ?? 3,
    color: json['color'] ?? '#2563EB',
  );
}