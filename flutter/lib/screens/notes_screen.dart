import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../providers/app_state.dart';
import '../models/note.dart';

class NotesListPage extends StatefulWidget {
  const NotesListPage({super.key});
  @override
  State<NotesListPage> createState() => _NotesListPageState();
}

class _NotesListPageState extends State<NotesListPage> {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = Theme.of(context);
    final allNotes = state.notes;
    final pinned = state.pinnedNotes;
    final unpinned = allNotes.where((n) => !n.pinned).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('云端笔记')),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _editNote(context, null),
      ),
      body: allNotes.isEmpty
          ? const Center(child: Text('暂无笔记，点击右下角添加', style: TextStyle(color: Colors.grey)))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (pinned.isNotEmpty) ...[
                  Text('置顶笔记', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.grey[600])),
                  const SizedBox(height: 6),
                  ...pinned.map((n) => _NoteTile(note: n)),
                  const SizedBox(height: 16),
                ],
                Text('全部笔记 (${allNotes.length})', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.grey[600])),
                const SizedBox(height: 6),
                ...unpinned.map((n) => _NoteTile(note: n)),
              ],
            ),
    );
  }

  void _editNote(BuildContext context, Note? existing) {
    final state = context.read<AppState>();
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final contentCtrl = TextEditingController(text: existing?.content ?? '');
    final courseCtrl = TextEditingController(text: existing?.courseName ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20, right: 20, top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(existing == null ? '新建笔记' : '编辑笔记', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: '标题', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: contentCtrl, decoration: const InputDecoration(labelText: '内容', border: OutlineInputBorder(), alignLabelWithHint: true), maxLines: 6),
            const SizedBox(height: 12),
            TextField(controller: courseCtrl, decoration: const InputDecoration(labelText: '关联课程（选填）', border: OutlineInputBorder())),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                child: Text(existing == null ? '保存笔记' : '更新笔记'),
                onPressed: () {
                  final title = titleCtrl.text.trim();
                  if (title.isEmpty) return;
                  if (existing == null) {
                    state.addNote(Note(
                      id: const Uuid().v4(), title: title,
                      content: contentCtrl.text, courseName: courseCtrl.text.trim(),
                    ));
                  } else {
                    existing.title = title;
                    existing.content = contentCtrl.text;
                    existing.courseName = courseCtrl.text.trim();
                    existing.updatedAt = DateTime.now();
                    state.updateNote(existing);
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
                  onPressed: () { state.deleteNote(existing.id); Navigator.pop(context); },
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                  child: const Text('删除笔记'),
                ),
              ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _NoteTile extends StatelessWidget {
  final Note note;
  const _NoteTile({required this.note});

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        leading: note.pinned
            ? const Icon(Icons.push_pin, color: Colors.blue, size: 22)
            : const Icon(Icons.note_alt_outlined, color: Colors.grey, size: 22),
        title: Text(note.title, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(
          note.content.length > 80 ? '${note.content.substring(0, 80)}...' : note.content,
          maxLines: 1, overflow: TextOverflow.ellipsis,
          style: TextStyle(color: Colors.grey[600], fontSize: 12),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(note.pinned ? Icons.push_pin : Icons.push_pin_outlined, size: 18),
              onPressed: () => state.togglePinNote(note.id),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 18),
              onPressed: () => _editNote(context, note),
            ),
          ],
        ),
      ),
    );
  }

  static void _editNote(BuildContext context, Note note) {
    // Reopen the edit dialog - handled through the parent's method
    // This is a workaround since we can't call the parent's private method
    final scaffold = Scaffold.maybeOf(context);
    final state = context.read<AppState>();
    final titleCtrl = TextEditingController(text: note.title);
    final contentCtrl = TextEditingController(text: note.content);
    final courseCtrl = TextEditingController(text: note.courseName);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('编辑笔记', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: '标题', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: contentCtrl, decoration: const InputDecoration(labelText: '内容', border: OutlineInputBorder()), maxLines: 6),
            const SizedBox(height: 12),
            TextField(controller: courseCtrl, decoration: const InputDecoration(labelText: '关联课程', border: OutlineInputBorder())),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: FilledButton(
              child: const Text('更新笔记'),
              onPressed: () {
                note.title = titleCtrl.text.trim();
                note.content = contentCtrl.text;
                note.courseName = courseCtrl.text.trim();
                note.updatedAt = DateTime.now();
                state.updateNote(note);
                Navigator.pop(context);
              },
            )),
            const SizedBox(height: 8),
            SizedBox(width: double.infinity, child: TextButton(
              onPressed: () { state.deleteNote(note.id); Navigator.pop(context); },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('删除笔记'),
            )),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
