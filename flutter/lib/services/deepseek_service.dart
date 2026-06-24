import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class DeepSeekService {
  static final DeepSeekService _instance = DeepSeekService._();
  factory DeepSeekService() => _instance;
  DeepSeekService._();

  String? _lastError;

  String? get lastError => _lastError;

  Future<String> sendMessage(String message, {String systemPrompt = ''}) async {
    _lastError = null;
    try {
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${ApiConfig.apiKey}',
      };
      final body = jsonEncode({
        'model': ApiConfig.model,
        'messages': [
          if (systemPrompt.isNotEmpty)
            {'role': 'system', 'content': systemPrompt},
          {'role': 'user', 'content': message},
        ],
        'max_tokens': ApiConfig.maxTokens,
        'temperature': ApiConfig.temperature,
      });
      final response = await http.post(
        Uri.parse('${ApiConfig.deepseekBaseUrl}${ApiConfig.chatEndpoint}'),
        headers: headers,
        body: body,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] ?? '';
      } else {
        _lastError = 'API错误: ${response.statusCode} ${response.body}';
        return '';
      }
    } catch (e) {
      _lastError = '请求失败: $e';
      return '';
    }
  }

  /// 将PPT提取的文本分割为知识点列表
  Future<List<Map<String, String>>> splitIntoKnowledgePoints(
      String pptText, String courseName) async {
    final systemPrompt = '你是一位护理学教学专家，擅长将课件内容整理为结构化的知识点。';
    final prompt = '''
请将以下"$courseName"课件内容拆分为独立的知识点条目。
对每条知识点，请以JSON格式返回，格式为：{"title":"知识点标题","content":"知识点详细内容"}

要求：
1. 每个知识点应该是一个独立、完整的概念或技能点
2. 标题简洁（10字以内），内容详细准确
3. 返回一个JSON数组

课件内容：
$pptText
''';
    final result = await sendMessage(prompt, systemPrompt: systemPrompt);
    if (result.isEmpty) return [];
    try {
      // 尝试从返回中提取JSON数组
      final cleaned = result.trim();
      final start = cleaned.indexOf('[');
      final end = cleaned.lastIndexOf(']');
      if (start != -1 && end > start) {
        final jsonStr = cleaned.substring(start, end + 1);
        final List<dynamic> list = jsonDecode(jsonStr);
        return list.map((e) => {
          'title': e['title']?.toString() ?? '',
          'content': e['content']?.toString() ?? '',
        }).toList();
      }
    } catch (_) {}
    return [];
  }

  /// AI生成通俗讲解
  Future<String> generateExplanation(
      String knowledgePointTitle, String knowledgePointContent) async {
    final prompt = '''
请用通俗易懂的语言解释以下护理学知识点。
要求：
1. 用生活化的类比帮助理解
2. 突出临床重点
3. 300字以内

知识点：$knowledgePointTitle
内容：$knowledgePointContent
''';
    return await sendMessage(prompt, systemPrompt: '你是一位擅长用比喻教学护理学知识的教授。');
  }

  /// 根据知识点生成自测题
  Future<Map<String, dynamic>?> generateQuizQuestion(
      String knowledgePointTitle, String knowledgePointContent) async {
    final prompt = '''
请根据以下护理学知识点出一道单项选择题，要求：
1. 题目贴合知识点核心内容
2. 提供4个选项，标注正确答案索引(0-3)
3. 提供答案解析
4. 以JSON格式返回：{"question":"题目","options":["A选项","B选项","C选项","D选项"],"answer":0,"explanation":"解析"}

知识点：$knowledgePointTitle
内容：$knowledgePointContent
''';
    final result = await sendMessage(prompt,
        systemPrompt: '你是一位护理学考试命题专家。');
    if (result.isEmpty) return null;
    try {
      final cleaned = result.trim();
      final start = cleaned.indexOf('{');
      final end = cleaned.lastIndexOf('}');
      if (start != -1 && end > start) {
        final jsonStr = cleaned.substring(start, end + 1);
        return jsonDecode(jsonStr) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  /// 根据考试信息生成阶段性学习计划
  Future<String> generateStudyPlan(String examName, DateTime examDate,
      List<String> courseNames, int daysAvailable) async {
    final prompt = '''
请为以下考试制定一个分阶段学习计划。
考试名称：$examName
考试日期：${examDate.toIso8601String().split('T')[0]}
涉及课程：${courseNames.join('、')}
距离考试还有：$daysAvailable天

要求：
1. 按时间阶段划分（基础阶段、强化阶段、冲刺阶段）
2. 每天具体学习任务
3. 包含复习建议
''';
    return await sendMessage(prompt,
        systemPrompt: '你是一位学习规划专家，擅长制定高效的备考计划。');
  }

  /// 从PPT文本生成艾宾浩斯闪卡
  Future<List<Map<String, String>>> generateFlashcards(
      String pptText, String courseName) async {
    final systemPrompt = '你是一位护理学教学专家。';
    final prompt = '''
请根据以下"$courseName"课件内容，生成10-15张艾宾浩斯记忆闪卡。
每张闪卡格式为：{"front":"正面问题","back":"背面答案"}
问题应简洁，答案应准确完整。
以JSON数组形式返回。

课件内容：
$pptText
''';
    final result = await sendMessage(prompt, systemPrompt: systemPrompt);
    if (result.isEmpty) return [];
    try {
      final cleaned = result.trim();
      final start = cleaned.indexOf('[');
      final end = cleaned.lastIndexOf(']');
      if (start != -1 && end > start) {
        final jsonStr = cleaned.substring(start, end + 1);
        final List<dynamic> list = jsonDecode(jsonStr);
        return list.map((e) => {
          'front': e['front']?.toString() ?? '',
          'back': e['back']?.toString() ?? '',
        }).toList();
      }
    } catch (_) {}
    return [];
  }

  /// 上传图片并识别（未来扩展用）
  Future<String> analyzeImage(String base64Image) async {
    if (ApiConfig.apiKey.isEmpty) return '请先在设置中配置API Key';
    try {
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${ApiConfig.apiKey}',
      };
      final body = jsonEncode({
        'model': 'deepseek-chat',
        'messages': [
          {'role': 'user', 'content': [
            {'type': 'text', 'text': '请识别并分析这个图片中与护理学相关的内容。'},
            {'type': 'image_url', 'image_url': {'url': 'data:image/jpeg;base64,$base64Image'}},
          ]},
        ],
        'max_tokens': ApiConfig.maxTokens,
      });
      final response = await http.post(
        Uri.parse('${ApiConfig.deepseekBaseUrl}${ApiConfig.chatEndpoint}'),
        headers: headers, body: body,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] ?? '';
      }
      return '图片分析失败: ${response.statusCode}';
    } catch (e) {
      return '分析出错: $e';
    }
  }
}