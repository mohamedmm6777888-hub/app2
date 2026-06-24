import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/exam.dart';
import '../models/course.dart';
import '../models/knowledge_point.dart';
import '../models/quiz_question.dart';
import '../models/flashcard.dart';
import '../models/note.dart';
import '../services/deepseek_service.dart';
import '../services/storage_service.dart';

class AppState extends ChangeNotifier {
  final StorageService _storage = StorageService();
  final DeepSeekService _ai = DeepSeekService();
  final _uuid = const Uuid();

  // ============ Data ============
  List<Exam> exams = [];
  List<Course> courses = [];
  List<KnowledgePoint> knowledgePoints = [];
  List<QuizQuestion> questions = [];
  List<Flashcard> flashcards = [];
  List<Note> notes = [];

  // ============ UI State ============
  bool isLoading = false;
  String? errorMessage;
  int _selectedTab = 0;
  bool apiKeyConfigured = false;

  // ============ Pomodoro State ============
  int pomodoroMode = 25;
  int pomodoroTimeLeft = 1500;
  bool pomodoroRunning = false;
  int pomodoroTodaySessions = 0;
  int pomodoroTotalSessions = 0;
  int pomodoroTodayMinutes = 0;
  List<Map<String, dynamic>> pomodoroTodayRecords = [];
  String pomodoroLastDate = '';

  // ============ Flashcard Review State ============
  int flashcardIndex = 0;
  bool flashcardFlipped = false;

  // ============ Quiz State ============
  int quizIndex = 0;

  int get selectedTab => _selectedTab;
  set selectedTab(int v) { _selectedTab = v; notifyListeners(); }

  // ============ Init ============
  Future<void> init() async {
    isLoading = true; notifyListeners();
    try {
      final key = await _storage.getApiKey();
      apiKeyConfigured = key.isNotEmpty;

      exams = await _storage.loadExams();
      courses = await _storage.loadCourses();
      knowledgePoints = await _storage.loadKnowledgePoints();
      questions = await _storage.loadQuestions();
      flashcards = await _storage.loadFlashcards();
      notes = await _storage.loadNotes();

      await _loadPomodoroStats();
      errorMessage = null;
    } catch (e) {
      errorMessage = '加载数据失败: $e';
    }
    isLoading = false; notifyListeners();
  }

  // ============ API Key ============
  Future<void> setApiKey(String key) async {
    await _storage.setApiKey(key);
    apiKeyConfigured = key.isNotEmpty;
    notifyListeners();
  }

  // ============ Courses ============
  Future<void> addCourse(Course course) async {
    courses.add(course);
    await _storage.saveCourses(courses);
    notifyListeners();
  }

  Future<void> updateCourse(Course course) async {
    final idx = courses.indexWhere((c) => c.id == course.id);
    if (idx != -1) { courses[idx] = course; await _storage.saveCourses(courses); notifyListeners(); }
  }

  Future<void> deleteCourse(String id) async {
    courses.removeWhere((c) => c.id == id);
    await _storage.saveCourses(courses);
    notifyListeners();
  }

  // ============ Exams ============
  Future<void> addExam(Exam exam) async {
    exams.add(exam);
    await _storage.saveExams(exams);
    notifyListeners();
  }

  Future<void> updateExam(Exam exam) async {
    final idx = exams.indexWhere((e) => e.id == exam.id);
    if (idx != -1) { exams[idx] = exam; await _storage.saveExams(exams); notifyListeners(); }
  }

  Future<void> deleteExam(String id) async {
    exams.removeWhere((e) => e.id == id);
    await _storage.saveExams(exams);
    notifyListeners();
  }

  // ============ AI Study Plan ============
  Future<String> generateStudyPlan(String examId) async {
    final exam = exams.firstWhere((e) => e.id == examId);
    final days = exam.daysRemaining;
    if (days <= 0) return '考试已过，无法生成计划';
    final saved = await _storage.getStudyPlan(examId);
    if (saved != null) return saved;
    final courseNames = exam.courseName.isNotEmpty ? [exam.courseName] : <String>[];
    final plan = await _ai.generateStudyPlan(exam.name, exam.date, courseNames, days);
    if (plan.isNotEmpty) {
      await _storage.saveStudyPlan(examId, plan);
    }
    return plan;
  }

  // ============ Knowledge Points (AI PPT) ============
  Future<void> processPptText(String pptText, String courseName) async {
    isLoading = true; notifyListeners();
    final results = await _ai.splitIntoKnowledgePoints(pptText, courseName);
    if (results.isEmpty) {
      errorMessage = _ai.lastError ?? 'AI解析失败，请检查API Key';
      isLoading = false; notifyListeners();
      return;
    }
    for (final r in results) {
      knowledgePoints.add(KnowledgePoint(
        id: _uuid.v4(), title: r['title'] ?? '',
        content: r['content'] ?? '', courseName: courseName,
      ));
    }
    await _storage.saveKnowledgePoints(knowledgePoints);
    // 同时生成闪卡
    final flashcardData = await _ai.generateFlashcards(pptText, courseName);
    for (final f in flashcardData) {
      flashcards.add(Flashcard(
        id: _uuid.v4(), front: f['front'] ?? '',
        back: f['back'] ?? '', subject: courseName,
      ));
    }
    await _storage.saveFlashcards(flashcards);
    isLoading = false; errorMessage = null; notifyListeners();
  }

  Future<void> toggleKnowledgePoint(String id) async {
    final idx = knowledgePoints.indexWhere((k) => k.id == id);
    if (idx != -1) {
      knowledgePoints[idx].completed = !knowledgePoints[idx].completed;
      await _storage.saveKnowledgePoints(knowledgePoints);
      notifyListeners();
    }
  }

  double get knowledgeProgress {
    if (knowledgePoints.isEmpty) return 0;
    return knowledgePoints.where((k) => k.completed).length / knowledgePoints.length;
  }

  // ============ AI Generate Explanation ============
  Future<String> getExplanation(String id) async {
    final kp = knowledgePoints.firstWhere((k) => k.id == id);
    return await _ai.generateExplanation(kp.title, kp.content);
  }

  Future<QuizQuestion?> generateQuizFromKnowledgePoint(String id) async {
    final kp = knowledgePoints.firstWhere((k) => k.id == id);
    final result = await _ai.generateQuizQuestion(kp.title, kp.content);
    if (result == null) return null;
    final question = QuizQuestion(
      id: _uuid.v4(), subject: kp.courseName,
      question: result['question'] ?? '',
      options: List<String>.from(result['options'] ?? []),
      answer: result['answer'] ?? 0,
      explanation: result['explanation'] ?? '',
    );
    questions.add(question);
    await _storage.saveQuestions(questions);
    notifyListeners();
    return question;
  }

  // ============ Questions ============
  List<QuizQuestion> get wrongQuestions =>
      questions.where((q) => q.answered && !q.correct).toList();

  List<QuizQuestion> get unansweredQuestions =>
      questions.where((q) => !q.answered).toList();

  Future<void> answerQuestion(String id, int userAnswer) async {
    final idx = questions.indexWhere((q) => q.id == id);
    if (idx != -1) {
      questions[idx].userAnswer = userAnswer.toString();
      questions[idx].answered = true;
      questions[idx].correct = userAnswer == questions[idx].answer;
      await _storage.saveQuestions(questions);
      notifyListeners();
    }
  }

  Future<void> addQuestion(QuizQuestion q) async {
    questions.add(q);
    await _storage.saveQuestions(questions);
    notifyListeners();
  }

  Future<void> deleteQuestion(String id) async {
    questions.removeWhere((q) => q.id == id);
    await _storage.saveQuestions(questions);
    notifyListeners();
  }

  // ============ Flashcards ============
  List<Flashcard> get dueFlashcards =>
      flashcards.where((f) => f.needsReview).toList();

  Future<void> reviewFlashcard(String id) async {
    final idx = flashcards.indexWhere((f) => f.id == id);
    if (idx != -1) {
      flashcards[idx].markReviewed();
      await _storage.saveFlashcards(flashcards);
      notifyListeners();
    }
  }

  Future<void> deleteFlashcard(String id) async {
    flashcards.removeWhere((f) => f.id == id);
    await _storage.saveFlashcards(flashcards);
    notifyListeners();
  }

  // ============ Notes ============
  Future<void> addNote(Note note) async {
    notes.add(note);
    await _storage.saveNotes(notes);
    notifyListeners();
  }

  Future<void> updateNote(Note note) async {
    final idx = notes.indexWhere((n) => n.id == note.id);
    if (idx != -1) {
      notes[idx] = note;
      await _storage.saveNotes(notes);
      notifyListeners();
    }
  }

  Future<void> deleteNote(String id) async {
    notes.removeWhere((n) => n.id == id);
    await _storage.saveNotes(notes);
    notifyListeners();
  }

  Future<void> togglePinNote(String id) async {
    final idx = notes.indexWhere((n) => n.id == id);
    if (idx != -1) {
      notes[idx].pinned = !notes[idx].pinned;
      await _storage.saveNotes(notes);
      notifyListeners();
    }
  }

  List<Note> get pinnedNotes => notes.where((n) => n.pinned).toList();

  // ============ Pomodoro ============
  Future<void> _loadPomodoroStats() async {
    final stats = await _storage.getPomodoroStats();
    pomodoroTotalSessions = stats['totalSessions'] ?? 0;
    pomodoroTodayMinutes = stats['todayMinutes'] ?? 0;
    pomodoroLastDate = stats['lastDate'] ?? '';
    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month}-${today.day}';
    if (pomodoroLastDate != todayStr) {
      pomodoroTodaySessions = 0;
      pomodoroTodayMinutes = 0;
      pomodoroTodayRecords = [];
    } else {
      pomodoroTodaySessions = stats['todaySessions'] ?? 0;
      pomodoroTodayMinutes = stats['todayMinutes'] ?? 0;
      final records = stats['records'];
      if (records != null) pomodoroTodayRecords = List<Map<String, dynamic>>.from(records);
    }
  }

  Future<void> completePomodoroSession() async {
    pomodoroTotalSessions++;
    pomodoroTodaySessions++;
    pomodoroTodayMinutes += pomodoroMode;
    final now = DateTime.now();
    final todayStr = '${now.year}-${now.month}-${now.day}';
    pomodoroLastDate = todayStr;
    pomodoroTodayRecords.add({
      'time': '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
      'minutes': pomodoroMode,
    });
    await _storage.savePomodoroStats({
      'totalSessions': pomodoroTotalSessions,
      'todaySessions': pomodoroTodaySessions,
      'todayMinutes': pomodoroTodayMinutes,
      'lastDate': todayStr,
      'records': pomodoroTodayRecords,
    });
    notifyListeners();
  }

  void resetPomodoroForNewDay() {
    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month}-${today.day}';
    if (pomodoroLastDate != todayStr) {
      pomodoroTodaySessions = 0;
      pomodoroTodayMinutes = 0;
      pomodoroTodayRecords = [];
      pomodoroLastDate = todayStr;
      notifyListeners();
    }
  }

  // ============ Export / Import (Cloud Sync) ============
  String exportAllData() {
    final data = {
      'exams': exams.map((e) => e.toJson()).toList(),
      'courses': courses.map((c) => c.toJson()).toList(),
      'knowledgePoints': knowledgePoints.map((k) => k.toJson()).toList(),
      'questions': questions.map((q) => q.toJson()).toList(),
      'flashcards': flashcards.map((f) => f.toJson()).toList(),
      'notes': notes.map((n) => n.toJson()).toList(),
      'exportDate': DateTime.now().toIso8601String(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  Future<String> importAllData(String jsonStr) async {
    try {
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      if (data.containsKey('exams')) {
        exams = (data['exams'] as List).map((e) => Exam.fromJson(e)).toList();
        await _storage.saveExams(exams);
      }
      if (data.containsKey('courses')) {
        courses = (data['courses'] as List).map((c) => Course.fromJson(c)).toList();
        await _storage.saveCourses(courses);
      }
      if (data.containsKey('knowledgePoints')) {
        knowledgePoints = (data['knowledgePoints'] as List).map((k) => KnowledgePoint.fromJson(k)).toList();
        await _storage.saveKnowledgePoints(knowledgePoints);
      }
      if (data.containsKey('questions')) {
        questions = (data['questions'] as List).map((q) => QuizQuestion.fromJson(q)).toList();
        await _storage.saveQuestions(questions);
      }
      if (data.containsKey('flashcards')) {
        flashcards = (data['flashcards'] as List).map((f) => Flashcard.fromJson(f)).toList();
        await _storage.saveFlashcards(flashcards);
      }
      if (data.containsKey('notes')) {
        notes = (data['notes'] as List).map((n) => Note.fromJson(n)).toList();
        await _storage.saveNotes(notes);
      }
      notifyListeners();
      return '导入成功: ${data.length} 项数据';
    } catch (e) {
      return '导入失败: $e';
    }
  }

  // ============ Statistics ============
  int get totalQuestions => questions.length;
  int get answeredQuestions => questions.where((q) => q.answered).length;
  int get correctQuestions => questions.where((q) => q.correct).length;
  int get wrongQuestionsCount => questions.where((q) => q.answered && !q.correct).length;
  double get correctRate => answeredQuestions > 0 ? correctQuestions / answeredQuestions : 0;
  int get totalFlashcards => flashcards.length;
  int get dueFlashcardsCount => dueFlashcards.length;
  List<Exam> get upcomingExams => exams.where((e) => e.daysRemaining >= 0).toList()
    ..sort((a, b) => a.daysRemaining.compareTo(b.daysRemaining));
}