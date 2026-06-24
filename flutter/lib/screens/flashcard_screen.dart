import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/flashcard.dart';

class FlashcardListPage extends StatefulWidget {
  const FlashcardListPage({super.key});
  @override
  State<FlashcardListPage> createState() => _FlashcardListPageState();
}

class _FlashcardListPageState extends State<FlashcardListPage> {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('艾宾浩斯闪卡')),
      body: state.flashcards.isEmpty
          ? const Center(child: Text('暂无闪卡，使用AI预习可自动生成', style: TextStyle(color: Colors.grey)))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Due review section
                if (state.dueFlashcards.isNotEmpty) ...[
                  Card(
                    color: Colors.blue.withOpacity(0.08),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                            child: const Icon(Icons.style, color: Colors.blue, size: 28),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('待复习 ${state.dueFlashcards.length} 张', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                Text('${state.flashcards.length} 张闪卡', style: TextStyle(color: Colors.grey[600])),
                              ],
                            ),
                          ),
                          FilledButton.icon(
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('开始复习'),
                            onPressed: () => _startReview(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Text('所有闪卡 (${state.flashcards.length})', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...state.flashcards.map((f) => _FlashcardTile(
                  flashcard: f,
                  onDelete: () => state.deleteFlashcard(f.id),
                  onTap: () => _showFlashcard(context, f),
                )),
              ],
            ),
    );
  }

  void _startReview(BuildContext context) {
    final state = context.read<AppState>();
    final due = state.dueFlashcards;
    if (due.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('没有待复习的闪卡')));
      return;
    }
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => _FlashcardReview(fronts: due.map((f) => f.front).toList(), backs: due.map((f) => f.back).toList(), ids: due.map((f) => f.id).toList()),
    ));
  }

  void _showFlashcard(BuildContext context, Flashcard f) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        content: StatefulBuilder(builder: (_, setState) {
          bool flipped = false;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () => setState(() => flipped = !flipped),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Container(
                    key: ValueKey(flipped),
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: flipped ? Colors.blue.withOpacity(0.05) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Column(
                      children: [
                        Text(flipped ? '答案' : '问题', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                        const SizedBox(height: 12),
                        Text(flipped ? f.back : f.front, textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, height: 1.5)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text('点击翻转 · 已复习${f.reviewCount}次 · 下次${f.nextReview?.toString().substring(0, 10) ?? "随时"}',
                  style: TextStyle(color: Colors.grey[500], fontSize: 12)),
            ],
          );
        }),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('关闭'))],
      ),
    );
  }
}

class _FlashcardTile extends StatelessWidget {
  final dynamic flashcard;
  final VoidCallback onDelete, onTap;
  const _FlashcardTile({required this.flashcard, required this.onDelete, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final due = flashcard.needsReview;
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        onTap: onTap,
        leading: Icon(due ? Icons.notifications_active : Icons.check_circle_outline,
            color: due ? Colors.orange : Colors.green, size: 22),
        title: Text(flashcard.front ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(flashcard.back ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.grey[600], fontSize: 12)),
        trailing: IconButton(icon: const Icon(Icons.delete_outline, size: 20), onPressed: onDelete),
      ),
    );
  }
}

class _FlashcardReview extends StatefulWidget {
  final List<String> fronts, backs;
  final List<String> ids;
  const _FlashcardReview({required this.fronts, required this.backs, required this.ids});

  @override
  State<_FlashcardReview> createState() => _FlashcardReviewState();
}

class _FlashcardReviewState extends State<_FlashcardReview> {
  int _index = 0;
  bool _flipped = false;
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    if (_done) {
      return Scaffold(
        appBar: AppBar(title: const Text('复习完成')),
        body: const Center(child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.celebration, size: 64, color: Colors.blue),
            SizedBox(height: 16),
            Text('复习完成！', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        )),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${_index + 1}/${widget.fronts.length}'),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => setState(() => _flipped = !_flipped),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Container(
                key: ValueKey(_flipped),
                margin: const EdgeInsets.symmetric(horizontal: 24),
                constraints: const BoxConstraints(minHeight: 200),
                decoration: BoxDecoration(
                  color: _flipped ? Colors.blue.withOpacity(0.05) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey[300]!, width: 1.5),
                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_flipped ? '答案' : '问题', style: TextStyle(color: Colors.grey[400], fontSize: 13)),
                        const SizedBox(height: 16),
                        Text(
                          _flipped ? widget.backs[_index] : widget.fronts[_index],
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500, height: 1.6),
                        ),
                        const SizedBox(height: 16),
                        Text('👆 点击翻转', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          if (_flipped) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.refresh, color: Colors.red),
                  label: const Text('不记得'),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red, padding: const EdgeInsets.symmetric(horizontal: 20)),
                  onPressed: () {
                    context.read<AppState>().reviewFlashcard(widget.ids[_index]);
                    setState(() {
                      if (_index < widget.fronts.length - 1) { _index++; _flipped = false; }
                      else _done = true;
                    });
                  },
                ),
                const SizedBox(width: 16),
                FilledButton.icon(
                  icon: const Icon(Icons.check),
                  label: const Text('记住了'),
                  onPressed: () {
                    context.read<AppState>().reviewFlashcard(widget.ids[_index]);
                    setState(() {
                      if (_index < widget.fronts.length - 1) { _index++; _flipped = false; }
                      else _done = true;
                    });
                  },
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}