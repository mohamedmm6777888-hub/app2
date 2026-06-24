import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_state.dart';
import '../models/exam.dart';
import 'exam_screen.dart';
import 'ai_preview_screen.dart';
import 'quiz_screen.dart';
import 'flashcard_screen.dart';
import 'pomodoro_screen.dart';
import 'notes_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const _DashboardPage(),
    const ExamListPage(),
    const AiPreviewPage(),
    const QuizListPage(),
    const FlashcardListPage(),
    const PomodoroPage(),
    const NotesListPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: Consumer<AppState>(
        builder: (context, state, _) {
          final dueCount = state.dueFlashcardsCount;
          return NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (i) => setState(() => _currentIndex = i),
            destinations: [
              const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: '首页'),
              const NavigationDestination(icon: Icon(Icons.event_note_outlined), selectedIcon: Icon(Icons.event_note), label: '考试'),
              NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome), label: 'AI预习'),
              NavigationDestination(icon: Icon(Icons.quiz_outlined), selectedIcon: Icon(Icons.quiz), label: '刷题'),
              NavigationDestination(
                icon: Badge.count(count: dueCount, isLabelVisible: dueCount > 0, child: const Icon(Icons.style_outlined)),
                selectedIcon: Badge.count(count: dueCount, isLabelVisible: dueCount > 0, child: const Icon(Icons.style)),
                label: '闪卡',
              ),
              const NavigationDestination(icon: Icon(Icons.timer_outlined), selectedIcon: Icon(Icons.timer), label: '专注'),
              const NavigationDestination(icon: Icon(Icons.note_alt_outlined), selectedIcon: Icon(Icons.note_alt), label: '笔记'),
            ],
          );
        },
      ),
    );
  }
}

// ====== Dashboard ======
class _DashboardPage extends StatelessWidget {
  const _DashboardPage();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('南医护考', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsPage())),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => state.init(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Greeting
            Text('学习概览', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('掌握学习进度，从容备战考试', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600])),
            const SizedBox(height: 16),

            // Stats Grid
            Row(
              children: [
                Expanded(child: _StatCard(icon: Icons.event_note, label: '考试', value: '${state.exams.length}', color: Colors.blue)),
                const SizedBox(width: 8),
                Expanded(child: _StatCard(icon: Icons.auto_awesome, label: '知识点', value: '${state.knowledgePoints.length}', color: Colors.green)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _StatCard(icon: Icons.quiz, label: '刷题', value: '${state.questions.length}', color: Colors.orange)),
                const SizedBox(width: 8),
                Expanded(child: _StatCard(icon: Icons.timer, label: '专注', value: '${state.pomodoroTotalSessions}', color: Colors.purple)),
              ],
            ),
            const SizedBox(height: 16),

            // Exam Countdown Section
            if (state.upcomingExams.isNotEmpty) ...[
              Row(
                children: [
                  const Icon(Icons.event_note, size: 20, color: Colors.blue),
                  const SizedBox(width: 6),
                  Text('考试倒计时', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 140,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: state.upcomingExams.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => _ExamCountdownCard(exam: state.upcomingExams[i]),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Knowledge Points Progress
            if (state.knowledgePoints.isNotEmpty) ...[
              _SectionTile(icon: Icons.auto_awesome, title: 'AI预习进度', action: '查看全部', onTap: () {}),
              const SizedBox(height: 8),
              _ProgressCard(
                progress: state.knowledgeProgress,
                text: '${(state.knowledgeProgress * 100).toStringAsFixed(0)}% 已完成 (${state.knowledgePoints.where((k) => k.completed).length}/${state.knowledgePoints.length})',
              ),
              const SizedBox(height: 16),
            ],

            // Wrong Questions Summary
            if (state.wrongQuestionsCount > 0) ...[
              _SectionTile(
                icon: Icons.refresh, title: '错题复习',
                value: '${state.wrongQuestionsCount}题待复习',
                onTap: () {},
              ),
              const SizedBox(height: 16),
            ],

            // Upcoming Flashcards
            if (state.dueFlashcardsCount > 0) ...[
              _SectionTile(
                icon: Icons.style, title: '待复习闪卡',
                value: '${state.dueFlashcardsCount}张',
                onTap: () {},
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color color;
  const _StatCard({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ExamCountdownCard extends StatelessWidget {
  final Exam exam;
  const _ExamCountdownCard({required this.exam});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final days = exam.daysRemaining;
    final color = days <= 3 ? Colors.red : (days <= 7 ? Colors.orange : Colors.blue);

    return Card(
      color: color.withOpacity(0.08),
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(exam.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 8),
            Text(exam.date.day.toString().padLeft(2, '0') + '/' + exam.date.month.toString().padLeft(2, '0'),
                style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            const Spacer(),
            Row(
              children: [
                Text('$days', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: color)),
                const SizedBox(width: 4),
                Text('天', style: TextStyle(fontSize: 14, color: color)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? value, action;
  final VoidCallback? onTap;
  const _SectionTile({required this.icon, required this.title, this.value, this.action, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.blue[600]),
        const SizedBox(width: 6),
        Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const Spacer(),
        if (value != null) Text(value!, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
        if (action != null) ...[
          const SizedBox(width: 8),
          TextButton(onPressed: onTap, child: Text(action!)),
        ],
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final double progress;
  final String text;
  const _ProgressCard({required this.progress, required this.text});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: Colors.grey[200],
              ),
            ),
          ],
        ),
      ),
    );
  }
}