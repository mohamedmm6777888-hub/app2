class QuizQuestion {
  final String id;
  String subject;
  String question;
  List<String> options;
  int answer;
  String explanation;
  String? userAnswer;
  bool answered;
  bool correct;

  QuizQuestion({
    required this.id, required this.subject, required this.question,
    required this.options, required this.answer, this.explanation = '',
    this.userAnswer, this.answered = false, this.correct = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'subject': subject, 'question': question,
    'options': options, 'answer': answer, 'explanation': explanation,
    'userAnswer': userAnswer, 'answered': answered, 'correct': correct,
  };

  factory QuizQuestion.fromJson(Map<String, dynamic> json) => QuizQuestion(
    id: json['id'], subject: json['subject'] ?? '',
    question: json['question'], options: List<String>.from(json['options']),
    answer: json['answer'], explanation: json['explanation'] ?? '',
    userAnswer: json['userAnswer'], answered: json['answered'] ?? false,
    correct: json['correct'] ?? false,
  );
}