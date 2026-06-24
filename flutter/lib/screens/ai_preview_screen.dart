import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/app_state.dart';
import '../services/ppt_service.dart';

class AiPreviewPage extends StatefulWidget {
  const AiPreviewPage({super.key});
  @override
  State<AiPreviewPage> createState() => _AiPreviewPageState();
}

class _AiPreviewPageState extends State<AiPreviewPage> {
  final _courseCtrl = TextEditingController();

  Future<void> _pickAndProcessFile() async {
    final courseName = _courseCtrl.text.trim();
    if (courseName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请输入课程名称')));
      return;
    }
    final state = context.read<AppState>();
    if (!state.apiKeyConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请先在设置中配置DeepSeek API Key')));
      return;
    }

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pptx', 'ppt', 'pdf', 'txt'],
      );
      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;
      String extractedText = '';

      if (file.extension == 'txt' && file.path != null) {
        extractedText = await File(file.path!).readAsString();
      } else if (file.extension == 'pptx' && file.path != null) {
        final pptService = PptService();
        extractedText = pptService.extractTextFromPptx(file.path!);
      } else if (file.bytes != null) {
        // 对于内存中的文件，尝试用PPT解析
        extractedText = PptxTextExtractor.extractText(file.bytes!);
      }

      if (extractedText.isEmpty) {
        // 如果提取不到文本，让用户粘贴
        _showTextInputDialog(courseName);
        return;
      }

      if (extractedText.length > 8000) {
        extractedText = extractedText.substring(0, 8000);
      }

      await state.processPptText(extractedText, courseName);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('AI解析完成！已生成 ${state.knowledgePoints.length} 个知识点')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('处理失败: $e')));
      }
    }
  }

  void _showTextInputDialog(String courseName) {
    final textCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('粘贴课件内容'),
        content: TextField(
          controller: textCtrl,
          maxLines: 8,
          decoration: const InputDecoration(
            hintText: '请粘贴PPT课件中的文本内容...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              final text = textCtrl.text.trim();
              if (text.isEmpty) return;
              final state = context.read<AppState>();
              final truncated = text.length > 8000 ? text.substring(0, 8000) : text;
              await state.processPptText(truncated, courseName);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('AI解析完成！已生成 ${state.knowledgePoints.length} 个知识点')),
                );
              }
            },
            child: const Text('提交AI解析'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _courseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('AI课前预习')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Upload Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.auto_awesome, color: Colors.blue),
                    ),
                    const SizedBox(width: 10),
                    Text('AI知识点提取', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  ]),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _courseCtrl,
                    decoration: const InputDecoration(labelText: '课程名称', hintText: '例：内科护理学', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.upload_file),
                      label: const Text('上传PPT/课件文件 (pptx/pdf/txt)'),
                      onPressed: _pickAndProcessFile,
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      icon: const Icon(Icons.edit_note),
                      label: const Text('手动粘贴课件内容'),
                      onPressed: () {
                        if (_courseCtrl.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请先输入课程名称')));
                          return;
                        }
                        _showTextInputDialog(_courseCtrl.text.trim());
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Knowledge Points Progress
          if (state.knowledgePoints.isNotEmpty) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Text('预习进度', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const Spacer(),
                      Text('${(state.knowledgeProgress * 100).toStringAsFixed(0)}%', style: TextStyle(color: Colors.blue[600], fontWeight: FontWeight.bold)),
                    ]),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: state.knowledgeProgress,
                        minHeight: 8,
                        backgroundColor: Colors.grey[200],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('${state.knowledgePoints.where((k) => k.completed).length}/${state.knowledgePoints.length} 个知识点已完成',
                        style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Knowledge Points List
            Text('知识点列表', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...state.knowledgePoints.map((kp) => _KnowledgePointTile(
              point: kp,
              onToggle: () => state.toggleKnowledgePoint(kp.id),
              onExplain: () => _showExplanation(context, kp.id, kp.title),
              onQuiz: () => _generateQuiz(context, kp.id, kp.title),
            )),
          ],

          if (state.isLoading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),

          if (state.knowledgePoints.isEmpty && !state.isLoading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('上传课件开始AI预习', style: TextStyle(color: Colors.grey))),
            ),
        ],
      ),
    );
  }

  void _showExplanation(BuildContext context, String kpId, String title) async {
    final state = context.read<AppState>();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: FutureBuilder<String>(
          future: state.getExplanation(kpId),
          builder: (_, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 80, child: Center(child: CircularProgressIndicator()));
            }
            return SingleChildScrollView(child: Text(snap.data ?? '获取失败', style: const TextStyle(height: 1.6)));
          },
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('关闭'))],
      ),
    );
  }

  void _generateQuiz(BuildContext context, String kpId, String title) async {
    final state = context.read<AppState>();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('生成 $title 练习题'),
        content: FutureBuilder(
          future: state.generateQuizFromKnowledgePoint(kpId),
          builder: (_, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 80, child: Center(child: CircularProgressIndicator()));
            }
            return const Text('已生成题目，请到"刷题"页面查看');
          },
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('关闭'))],
      ),
    );
  }
}

class _KnowledgePointTile extends StatelessWidget {
  final dynamic point;
  final VoidCallback onToggle, onExplain, onQuiz;

  const _KnowledgePointTile({
    required this.point, required this.onToggle,
    required this.onExplain, required this.onQuiz,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        leading: Checkbox(value: point.completed, onChanged: (_) => onToggle()),
        title: Text(point.title ?? '', style: TextStyle(
          fontWeight: FontWeight.w500,
          decoration: point.completed ? TextDecoration.lineThrough : null,
          color: point.completed ? Colors.grey : null,
        )),
        subtitle: point.content != null && point.content.length > 60
            ? Text('${point.content.substring(0, 60)}...', maxLines: 1, overflow: TextOverflow.ellipsis)
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.volume_up_outlined, size: 20), tooltip: 'AI讲解', onPressed: onExplain),
            IconButton(icon: const Icon(Icons.quiz_outlined, size: 20), tooltip: '生成习题', onPressed: onQuiz),
          ],
        ),
      ),
    );
  }
}