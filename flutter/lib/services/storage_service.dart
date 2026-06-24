import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/exam.dart';
import '../models/course.dart';
import '../models/knowledge_point.dart';
import '../models/quiz_question.dart';
import '../models/flashcard.dart';
import '../models/note.dart';
import '../config/api_config.dart';

class StorageService {
  static final StorageService _instance = StorageService._();
  factory StorageService() => _instance;
  StorageService._();

  // ============ Exams ============
  Future<List<Exam>> loadExams() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('exams');
    if (data == null) return [];
    final list = jsonDecode(data) as List;
    return list.map((e) => Exam.fromJson(e)).toList();
  }

  Future<void> saveExams(List<Exam> exams) async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(exams.map((e) => e.toJson()).toList());
    await prefs.setString('exams', data);
  }

  // ============ Courses ============
  Future<List<Course>> loadCourses() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('courses');
    if (data == null) return _defaultCourses();
    final list = jsonDecode(data) as List;
    return list.map((e) => Course.fromJson(e)).toList();
  }

  Future<void> saveCourses(List<Course> courses) async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(courses.map((e) => e.toJson()).toList());
    await prefs.setString('courses', data);
  }

  List<Course> _defaultCourses() {
    return [
      Course(id: 'c1', name: '基础护理学', teacher: '', semester: '大一下', credit: 4, color: '#2563EB'),
      Course(id: 'c2', name: '内科护理学', teacher: '', semester: '大二上', credit: 5, color: '#059669'),
      Course(id: 'c3', name: '外科护理学', teacher: '', semester: '大二上', credit: 5, color: '#D97706'),
      Course(id: 'c4', name: '妇产科护理学', teacher: '', semester: '大二下', credit: 3, color: '#DB2777'),
      Course(id: 'c5', name: '儿科护理学', teacher: '', semester: '大二下', credit: 3, color: '#0284C7'),
      Course(id: 'c6', name: '护理心理学', teacher: '', semester: '大二上', credit: 2, color: '#7C3AED'),
      Course(id: 'c7', name: '护理管理学', teacher: '', semester: '大三上', credit: 2, color: '#0D9488'),
      Course(id: 'c8', name: '社区护理学', teacher: '', semester: '大三上', credit: 2, color: '#CA8A04'),
      Course(id: 'c9', name: '急救护理学', teacher: '', semester: '大三上', credit: 3, color: '#DC2626'),
      Course(id: 'c10', name: '护理伦理学', teacher: '', semester: '大二下', credit: 2, color: '#9D174D'),
    ];
  }

  // ============ Knowledge Points ============
  Future<List<KnowledgePoint>> loadKnowledgePoints() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('knowledge_points');
    if (data == null) return [];
    final list = jsonDecode(data) as List;
    return list.map((e) => KnowledgePoint.fromJson(e)).toList();
  }

  Future<void> saveKnowledgePoints(List<KnowledgePoint> points) async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(points.map((e) => e.toJson()).toList());
    await prefs.setString('knowledge_points', data);
  }

  // ============ Questions ============
  Future<List<QuizQuestion>> loadQuestions() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('questions');
    if (data == null) return [];
    final list = jsonDecode(data) as List;
    return list.map((e) => QuizQuestion.fromJson(e)).toList();
  }

  Future<void> saveQuestions(List<QuizQuestion> questions) async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(questions.map((e) => e.toJson()).toList());
    await prefs.setString('questions', data);
  }

  // ============ Flashcards ============
  Future<List<Flashcard>> loadFlashcards() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('flashcards');
    if (data == null) return [];
    final list = jsonDecode(data) as List;
    return list.map((e) => Flashcard.fromJson(e)).toList();
  }

  Future<void> saveFlashcards(List<Flashcard> flashcards) async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(flashcards.map((e) => e.toJson()).toList());
    await prefs.setString('flashcards', data);
  }

  // ============ Notes ============
  Future<List<Note>> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('notes');
    if (data == null) return [];
    final list = jsonDecode(data) as List;
    return list.map((e) => Note.fromJson(e)).toList();
  }

  Future<void> saveNotes(List<Note> notes) async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(notes.map((e) => e.toJson()).toList());
    await prefs.setString('notes', data);
  }

  // ============ API Key ============
  Future<String> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    final key = prefs.getString('deepseek_api_key') ?? '';
    ApiConfig.apiKey = key;
    return key;
  }

  Future<void> setApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('deepseek_api_key', key);
    ApiConfig.apiKey = key;
  }

  // ============ Study Plan ============
  Future<String?> getStudyPlan(String examId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('study_plan_$examId');
  }

  Future<void> saveStudyPlan(String examId, String plan) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('study_plan_$examId', plan);
  }

  // ============ Pomodoro Stats ============
  Future<Map<String, dynamic>> getPomodoroStats() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('pomodoro_stats');
    if (data == null) return {'totalSessions': 0, 'totalMinutes': 0, 'todaySessions': 0, 'todayMinutes': 0, 'lastDate': ''};
    return jsonDecode(data);
  }

  Future<void> savePomodoroStats(Map<String, dynamic> stats) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pomodoro_stats', jsonEncode(stats));
  }
}