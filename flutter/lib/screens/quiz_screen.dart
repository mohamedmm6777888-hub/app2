import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';

class QuizListPage extends StatefulWidget {
  const QuizListPage({super.key});
  @override
  State<QuizListPage> createState() => _QuizListPageState();
}

class _QuizListPageState extends State<QuizListPage> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('刷题'),
        bottom: TabBar(
          controller: _tabCtrl,
          tabs: [
            Tab(text: '全部 (${state.questions.length})'),
            Tab(text: '未做 (${state.unansweredQuestions.length})'),
            Tab(text: '错题本 (${state.wrongQuestionsCount})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _QuestionList(questions: state.questions),
          _QuestionList(questions: state.unansweredQuestions),
          _QuestionList(questions: state.wrongQuestions, wrongBook: true),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('添加题目'),
        onPressed: () => _showAddQuestionDialog(context),
      ),
    );
  }

  void _showAddQuestionDialog(BuildContext context) {
    final qCtrl = TextEditingController();
    final optCtrls = [TextEditingController(), TextEditingController(), TextEditingController(), TextEditingController()];
    final explCtrl = TextEditingController();
    int correctAnswer = 0;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (_, setDialogState) {
        return AlertDialog(
          title: const Text('添加题目'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: qCtrl, decoration: const InputDecoration(labelText: '题目', border: OutlineInputBorder()), maxLines: 2),
                const SizedBox(height: 8),
                ...List.generate(4, (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Radio<int>(value: i, groupValue: correctAnswer, onChanged: (v) => setDialogState(() => correctAnswer = v!)),
                      Expanded(child: TextField(controller: optCtrls[i], decoration: InputDecoration(labelText: '选项${String.fromCharCode(65 + i)}', border: const OutlineInputBorder(), isDense: true))),
                    ],
                  ),
                )),
                TextField(controller: explCtrl, decoration: const InputDecoration(labelText: '解析', border: OutlineInputBorder()), maxLines: 2),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
            FilledButton(onPressed: () {
              if (qCtrl.text.trim().isEmpty) return;
              final state = context.read<AppState>();
              state.addQuestion(createQuestion(
                qCtrl.text.trim(), optCtrls.map((c) => c.text.trim()).toList(), correctAnswer, explCtrl.text.trim(),
              ));
              Navigator.pop(context);
            }, child: const Text('添加')),
          ],
        );
      }),
    );
  }
}

// 辅助函数（在多个地方使用）
import '../models/quiz_question.dart';
import 'package:uuid/uuid.dart';

QuizQuestion createQuestion(String question, List<String> options, int answer, String explanation) {
  return QuizQuestion(
    id: const Uuid().v4(), subject: '',
    question: question, options: options,
    answer: answer, explanation: explanation,
  );
}

class _QuestionList extends StatelessWidget {
  final List<dynamic> questions;
  final bool wrongBook;
  const _QuestionList({required this.questions, this.wrongBook = false});

  @override
  Widget build(BuildContext context) {
    if (questions.isEmpty) {
      return const Center(child: Text('暂无题目', style: TextStyle(color: Colors.grey)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: questions.length,
      itemBuilder: (_, i) => _QuestionCard(question: questions[i], index: i),
    );
  }
}

class _QuestionCard extends StatefulWidget {
  final dynamic question;
  final int index;
  const _QuestionCard({required this.question, required this.index});

  @override
  State<_QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<_QuestionCard> {
  int? _selected;
  bool _showResult = false;

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${widget.index + 1}. ${q.question}', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, height: 1.4)),
            const SizedBox(height: 10),
            ...List.generate(q.options.length, (i) {
              Color? bgColor;
              Color? borderColor;
              if (_showResult) {
                if (i == q.answer) { bgColor = Colors.green.withOpacity(0.1); borderColor = Colors.green; }
                else if (i == _selected && _selected != q.answer) { bgColor = Colors.red.withOpacity(0.1); borderColor = Colors.red; }
              } else if (_selected == i) {
                bgColor = Colors.blue.withOpacity(0.1); borderColor = Colors.blue;
              }
              return GestureDetector(
                onTap: _showResult ? null : () {
                  setState(() {
                    _selected = i;
                    _showResult = true;
                  });
                  context.read<AppState>().answerQuestion(q.id, i);
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: borderColor ?? Colors.grey[300]!, width: borderColor != null ? 2 : 1),
                  ),
                  child: Row(
                    children: [
                      Text('${String.fromCharCode(65 + i)}. ', style: TextStyle(fontWeight: FontWeight.bold, color: borderColor)),
                      Expanded(child: Text(q.options[i])),
                      if (_showResult && i == q.answer)
                        const Icon(Icons.check_circle, color: Colors.green, size: 20),
                      if (_showResult && i == _selected && _selected != q.answer)
                        const Icon(Icons.cancel, color: Colors.red, size: 20),
                    ],
                  ),
                ),
              );
            }),
            if (_showResult && q.explanation.isNotEmpty) ...[
              const Divider(),
              Row(
                children: [
                  Icon(Icons.lightbulb_outline, size: 16, color: Colors.amber[700]),
                  const SizedBox(width: 6),
                  Expanded(child: Text(q.explanation, style: TextStyle(color: Colors.grey[700], fontSize: 13, height: 1.4))),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}