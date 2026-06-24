class Flashcard {
  final String id;
  String front;
  String back;
  String subject;
  int reviewCount;
  DateTime? nextReview;
  int interval; // in hours (Ebbinghaus: 1, 2, 4, 7, 15)

  Flashcard({
    required this.id, required this.front, required this.back,
    this.subject = '', this.reviewCount = 0, this.nextReview,
    this.interval = 1,
  });

  void markReviewed() {
    reviewCount++;
    final stages = [1, 2, 4, 7, 15, 30];
    interval = reviewCount < stages.length ? stages[reviewCount] : 30;
    nextReview = DateTime.now().add(Duration(hours: interval));
  }

  bool get needsReview {
    if (nextReview == null) return true;
    return DateTime.now().isAfter(nextReview!);
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'front': front, 'back': back, 'subject': subject,
    'reviewCount': reviewCount,
    'nextReview': nextReview?.toIso8601String(),
    'interval': interval,
  };

  factory Flashcard.fromJson(Map<String, dynamic> json) => Flashcard(
    id: json['id'], front: json['front'], back: json['back'],
    subject: json['subject'] ?? '',
    reviewCount: json['reviewCount'] ?? 0,
    nextReview: json['nextReview'] != null
        ? DateTime.parse(json['nextReview']) : null,
    interval: json['interval'] ?? 1,
  );
}