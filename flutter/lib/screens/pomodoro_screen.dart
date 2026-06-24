import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';

class PomodoroPage extends StatefulWidget {
  const PomodoroPage({super.key});
  @override
  State<PomodoroPage> createState() => _PomodoroPageState();
}

class _PomodoroPageState extends State<PomodoroPage> {
  Timer? _timer;
  int _timeLeft = 1500; // 25 min
  int _mode = 25;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    state.resetPomodoroForNewDay();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _setMode(int minutes) {
    setState(() {
      _mode = minutes;
      _timeLeft = minutes * 60;
      if (_running) { _timer?.cancel(); _running = false; }
    });
  }

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
    } else {
      setState(() => _running = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_timeLeft <= 0) {
          _timer?.cancel();
          setState(() => _running = false);
          context.read<AppState>().completePomodoroSession();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('🎉 完成${_mode}分钟专注！'), backgroundColor: Colors.green),
            );
          }
          _setMode(_mode);
        } else {
          setState(() => _timeLeft--);
        }
      });
    }
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _timeLeft = _mode * 60;
      _running = false;
    });
  }

  String get _timeStr {
    final m = _timeLeft ~/ 60;
    final s = _timeLeft % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  double get _progress {
    final total = _mode * 60;
    return total > 0 ? (_mode * 60 - _timeLeft) / total : 0;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('番茄专注')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Mode tabs
          Row(
            children: [
              _ModeChip(label: '专注 25分', active: _mode == 25, onTap: () => _setMode(25)),
              const SizedBox(width: 8),
              _ModeChip(label: '短休 5分', active: _mode == 5, onTap: () => _setMode(5)),
              const SizedBox(width: 8),
              _ModeChip(label: '长休 15分', active: _mode == 15, onTap: () => _setMode(15)),
            ],
          ),
          const SizedBox(height: 24),

          // Timer circle
          Center(
            child: SizedBox(
              width: 220, height: 220,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 200, height: 200,
                    child: CircularProgressIndicator(
                      value: _progress,
                      strokeWidth: 8,
                      backgroundColor: Colors.grey[200],
                      color: _mode >= 25 ? Colors.blue : Colors.green,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_timeStr, style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, letterSpacing: 2)),
                      const SizedBox(height: 4),
                      Text(_mode >= 25 ? '专注时间' : '休息时间', style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton.icon(
                icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                label: Text(_running ? '暂停' : '开始'),
                onPressed: _toggle,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(width: 16),
              OutlinedButton(
                onPressed: _reset,
                child: const Text('重置'),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14)),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Stats
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _PomoStat(label: '今日完成', value: '${state.pomodoroTodaySessions}', icon: Icons.check_circle, color: Colors.green),
                  _PomoStat(label: '累计专注', value: '${state.pomodoroTotalSessions}', icon: Icons.timer, color: Colors.blue),
                  _PomoStat(label: '今日分钟', value: '${state.pomodoroTodayMinutes}', icon: Icons.access_time, color: Colors.orange),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Today records
          if (state.pomodoroTodayRecords.isNotEmpty) ...[
            Text('今日记录', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...state.pomodoroTodayRecords.map((r) => Card(
              margin: const EdgeInsets.only(bottom: 4),
              child: ListTile(
                leading: const Icon(Icons.check_circle_outline, color: Colors.green),
                title: Text('${r['time']} 完成 ${r['minutes']}分钟专注'),
                dense: true,
              ),
            )),
          ],
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _ModeChip({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? Colors.blue : Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(label, textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w600, color: active ? Colors.white : Colors.grey[700])),
        ),
      ),
    );
  }
}

class _PomoStat extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _PomoStat({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      ],
    );
  }
}