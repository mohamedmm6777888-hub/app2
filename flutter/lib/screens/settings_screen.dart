import 'package:flutter/services.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:convert';
import '../providers/app_state.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _keyCtrl = TextEditingController();
  bool _keyVisible = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    _keyCtrl.text = state.apiKeyConfigured ? '已配置' : '';
  }

  @override
  void dispose() {
    _keyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // API Key Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: state.apiKeyConfigured
                            ? Colors.green.withOpacity(0.1)
                            : Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        state.apiKeyConfigured ? Icons.check_circle : Icons.key,
                        color: state.apiKeyConfigured ? Colors.green : Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text('DeepSeek API 配置', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  ]),
                  const SizedBox(height: 8),
                  Text('在 https://platform.deepseek.com 注册获取API Key',
                      style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _keyCtrl,
                    obscureText: !_keyVisible,
                    decoration: InputDecoration(
                      labelText: 'API Key',
                      hintText: 'sk-xxxxxxxxxxxxxxxx',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(_keyVisible ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setState(() => _keyVisible = !_keyVisible),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.save),
                      label: const Text('保存API Key'),
                      onPressed: () async {
                        final key = _keyCtrl.text.trim();
                        if (key.isEmpty || key == '已配置') return;
                        await state.setApiKey(key);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('API Key已保存')),
                          );
                        }
                      },
                    ),
                  ),
                  if (!state.apiKeyConfigured)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text('⚠️ 未配置API Key，AI功能无法使用',
                          style: TextStyle(color: Colors.orange[700], fontSize: 12)),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Data Management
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
                      child: const Icon(Icons.cloud_sync, color: Colors.blue),
                    ),
                    const SizedBox(width: 10),
                    Text('数据管理', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  ]),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.upload),
                      label: const Text('导出数据 (备份)'),
                      onPressed: () => _exportData(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.download),
                      label: const Text('导入数据 (恢复)'),
                      onPressed: () => _importData(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.delete_sweep),
                      label: const Text('清除所有数据'),
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                      onPressed: () => _clearAllData(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // About
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.purple.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.info_outline, color: Colors.purple),
                    ),
                    const SizedBox(width: 10),
                    Text('关于', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  ]),
                  const SizedBox(height: 8),
                  Text('南医护考 v1.0.0', style: const TextStyle(fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Text('专为南京医科大学护理学院学生设计', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                  const SizedBox(height: 4),
                  Text('基于 Flutter 3.x + DeepSeek API', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                ],
              ),
            ),
          ),

          // Stats
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('学习统计', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  _StatRow(label: '课程数量', value: '${state.courses.length}'),
                  _StatRow(label: '考试安排', value: '${state.exams.length}'),
                  _StatRow(label: '知识点', value: '${state.knowledgePoints.length}'),
                  _StatRow(label: '题目数量', value: '${state.questions.length}'),
                  _StatRow(label: '正确率', value: state.answeredQuestions > 0 ? '${(state.correctRate * 100).toStringAsFixed(1)}%' : '暂无'),
                  _StatRow(label: '闪卡数量', value: '${state.flashcards.length}'),
                  _StatRow(label: '笔记数量', value: '${state.notes.length}'),
                  _StatRow(label: '累计番茄', value: '${state.pomodoroTotalSessions}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _exportData(BuildContext context) async {
    final state = context.read<AppState>();
    final jsonStr = state.exportAllData();

    // Save to a temp file and share
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/nursing_app_backup.json');
      await file.writeAsString(jsonStr, flush: true);

      // For mobile: use share_plus
      await Share.shareXFiles([XFile(file.path)], text: '南医护考数据备份');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('数据导出成功！')),
        );
      }
    } catch (e) {
      // On web or if share fails, copy to clipboard
      await Clipboard.setData(ClipboardData(text: jsonStr));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('数据已复制到剪贴板')),
        );
      }
    }
  }

  void _importData(BuildContext context) async {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('导入数据'),
        content: TextField(
          controller: controller,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: '粘贴之前导出的JSON数据...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          FilledButton(onPressed: () async {
            final json = controller.text.trim();
            if (json.isEmpty) return;
            final state = context.read<AppState>();
            final result = await state.importAllData(json);
            if (mounted) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result)));
            }
          }, child: const Text('导入')),
        ],
      ),
    );
  }

  void _clearAllData(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('确认清除所有数据？'),
        content: const Text('此操作不可恢复，确定要继续吗？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              final state = context.read<AppState>();
              // Clear all data by setting empty lists
              state.exams.clear();
              state.courses.clear();
              state.knowledgePoints.clear();
              state.questions.clear();
              state.flashcards.clear();
              state.notes.clear();
              await state.init(); // reload fresh
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('已清除所有数据')),
                );
              }
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('确认清除'),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label, value;
  const _StatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: TextStyle(color: Colors.grey[600]))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}