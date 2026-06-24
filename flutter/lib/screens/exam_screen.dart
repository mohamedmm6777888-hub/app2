import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../providers/app_state.dart';
import '../models/exam.dart';

class ExamListPage extends StatefulWidget {
  const ExamListPage({super.key});
  @override
  State<ExamListPage> createState() => _ExamListPageState();
}

class _ExamListPageState extends State<ExamListPage> {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('考试管理')),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _showExamDialog(context, null),
      ),
      body: state.exams.isEmpty
          ? const Center(child: Text('暂无考试，点击右下角添加', style: TextStyle(color: Colors.grey)))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.exams.length,
              itemBuilder: (_, i) {
                final exam = state.exams[i];
                final days = exam.daysRemaining;
                final color = days <= 3 ? Colors.red : (days <= 7 ? Colors.orange : Colors.blue);
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: Container(
                      width: 54, height: 54,
                      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(14)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('$days', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
                          Text('天', style: TextStyle(fontSize: 11, color: color)),
                        ],
                      ),
                    ),
                    title: Text(exam.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${DateFormat('yyyy-MM-dd').format(exam.date)}  ${exam.remainingText}'
                        '${exam.courseName.isNotEmpty ? '  ·  ${exam.courseName}' : ''}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.auto_awesome, size: 20),
                          tooltip: '生成学习计划',
                          onPressed: () => _showStudyPlan(context, exam),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () => _showExamDialog(context, exam),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showExamDialog(BuildContext context, Exam? existing) {
    final state = context.read<AppState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final courseCtrl = TextEditingController(text: existing?.courseName ?? '');
    final noteCtrl = TextEditingController(text: existing?.note ?? '');
    DateTime selectedDate = existing?.date ?? DateTime.now().add(const Duration(days: 30));
    String examType = existing?.examType ?? 'final';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(builder: (_, setDialogState) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20, right: 20, top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(existing == null ? '添加考试' : '编辑考试', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: '考试名称', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: courseCtrl, decoration: const InputDecoration(labelText: '关联课程', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today, size: 18),
                      label: Text(DateFormat('yyyy-MM-dd').format(selectedDate)),
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
                        );
                        if (d != null) setDialogState(() => selectedDate = d);
                      },
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: examType,
                      decoration: const InputDecoration(labelText: '类型', border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(value: 'midterm', child: Text('期中')), DropdownMenuItem(value: 'final', child: Text('期末')),
                        DropdownMenuItem(value: 'quiz', child: Text('测验')), DropdownMenuItem(value: 'practical', child: Text('技能')),
                        DropdownMenuItem(value: 'other', child: Text('其他')),
                      ],
                      onChanged: (v) { if (v != null) setDialogState(() => examType = v); },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(controller: noteCtrl, decoration: const InputDecoration(labelText: '备注', border: OutlineInputBorder(), hintText: '地点/注意事项')),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  child: Text(existing == null ? '添加考试' : '保存修改'),
                  onPressed: () {
                    final name = nameCtrl.text.trim();
                    if (name.isEmpty) return;
                    final uuid = const Uuid();
                    if (existing == null) {
                      state.addExam(Exam(id: uuid.v4(), name: name, courseName: courseCtrl.text.trim(),
                          date: selectedDate, examType: examType, note: noteCtrl.text.trim()));
                    } else {
                      existing.name = name;
                      existing.courseName = courseCtrl.text.trim();
                      existing.date = selectedDate;
                      existing.examType = examType;
                      existing.note = noteCtrl.text.trim();
                      state.updateExam(existing);
                    }
                    Navigator.pop(context);
                  },
                ),
              ),
              if (existing != null) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      state.deleteExam(existing.id);
                      Navigator.pop(context);
                    },
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    child: const Text('删除考试'),
                  ),
                ),
              ],
              const SizedBox(height: 16),
            ],
          ),
        );
      }),
    );
  }

  void _showStudyPlan(BuildContext context, Exam exam) async {
    final state = context.read<AppState>();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(children: [
          const Icon(Icons.auto_awesome, color: Colors.blue),
          const SizedBox(width: 8),
          Expanded(child: Text('${exam.name} 学习计划', style: const TextStyle(fontSize: 16))),
        ]),
        content: FutureBuilder<String>(
          future: state.generateStudyPlan(exam.id),
          builder: (_, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 120, child: Center(child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [CircularProgressIndicator(), SizedBox(height: 12), Text('AI正在生成学习计划...')],
              )));
            }
            if (snap.hasError || snap.data == null || snap.data!.isEmpty) {
              return Text(snap.error?.toString() ?? '生成失败，请检查API Key是否配置');
            }
            return SingleChildScrollView(
              child: Text(snap.data!, style: const TextStyle(fontSize: 14, height: 1.6)),
            );
          },
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('关闭'))],
      ),
    );
  }
}