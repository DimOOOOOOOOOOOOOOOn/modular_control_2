// ============================================================
// main.dart
// Запуск: flutter run -d windows  (всі 4 завдання)
//         flutter run -d chrome   (1, 3, 4 — sqflite не підтримує веб)
// ============================================================

import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'task1_settings_service.dart';
import 'task2_task_database.dart';
import 'task3_post_api_client.dart';
import 'task4_calculator_widget.dart';

void main() {
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Модульний контроль 2',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: const HomeScreen(),
      );
}

// ── Головне меню ──────────────────────────────────────────────

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: const Text('Модульний контроль 2'), centerTitle: true),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _card(context, '1', 'SharedPreferences', 'Тема, мова, дата входу',
                Colors.blue, const Task1Screen()),
            _card(
                context,
                '2',
                'SQLite CRUD',
                'Додати / виконати / видалити задачу',
                Colors.green,
                const Task2Screen()),
            _card(
                context,
                '3',
                'REST API',
                'GET · POST · DELETE → jsonplaceholder',
                Colors.orange,
                const Task3Screen()),
            _card(
                context,
                '4',
                'Калькулятор',
                'Всі 4 операції · iOS-стиль · тести',
                Colors.purple,
                const _CalcScreen()),
          ],
        ),
      );

  Widget _card(BuildContext ctx, String n, String title, String sub,
          Color color, Widget screen) =>
      Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: CircleAvatar(
            backgroundColor: color,
            child: Text(n,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          title:
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(sub),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () =>
              Navigator.push(ctx, MaterialPageRoute(builder: (_) => screen)),
        ),
      );
}

// ── Обгортка для калькулятора (чорний фон + AppBar) ──────────

class _CalcScreen extends StatelessWidget {
  const _CalcScreen();
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: const Text('Завдання 4 — Калькулятор'),
          elevation: 0,
        ),
        body: const CalculatorWidget(),
      );
}

// ══════════════════════════════════════════════════════════════
// ЗАВДАННЯ 1 — SharedPreferences
// ══════════════════════════════════════════════════════════════

class Task1Screen extends StatefulWidget {
  const Task1Screen({super.key});
  @override
  State<Task1Screen> createState() => _Task1ScreenState();
}

class _Task1ScreenState extends State<Task1Screen> {
  final _s = SettingsService();
  String _log = 'Натисніть кнопку для демонстрації';

  Future<void> _demo() async {
    await _s.saveTheme(true);
    await _s.saveLanguage('en');
    await _s.saveLastLogin(DateTime.now());
    final isDark = await _s.loadTheme();
    final lang = await _s.loadLanguage();
    final login = await _s.loadLastLogin();
    setState(() => _log = '✅ Збережено і завантажено:\n\n'
        'saveTheme(true)     → loadTheme()     = $isDark\n'
        'saveLanguage("en")  → loadLanguage()  = "$lang"\n'
        'saveLastLogin(now)  → loadLastLogin() =\n$login');
  }

  Future<void> _clear() async {
    await _s.clearAll();
    setState(() => _log = '🗑️ clearAll() виконано:\n\n'
        'loadTheme()     = false  ← default\n'
        'loadLanguage()  = "uk"   ← default\n'
        'loadLastLogin() = null   ← default');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Завдання 1 — SharedPreferences')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.save),
              label: const Text('saveTheme + saveLanguage + saveLastLogin'),
              onPressed: _demo,
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              icon: const Icon(Icons.delete_outline),
              label: const Text('clearAll()'),
              onPressed: _clear,
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade100),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: SingleChildScrollView(
                  child: Text(_log,
                      style: const TextStyle(
                          fontFamily: 'monospace', fontSize: 13)),
                ),
              ),
            ),
          ]),
        ),
      );
}

// ══════════════════════════════════════════════════════════════
// ЗАВДАННЯ 2 — SQLite
// ══════════════════════════════════════════════════════════════

class Task2Screen extends StatefulWidget {
  const Task2Screen({super.key});
  @override
  State<Task2Screen> createState() => _Task2ScreenState();
}

class _Task2ScreenState extends State<Task2Screen> {
  final _db = TaskDatabase();
  final _ctrl = TextEditingController();
  List<Map<String, dynamic>> _tasks = [];
  List<Map<String, dynamic>> _active = [];
  bool _ready = false;
  bool _showOnlyActive = false;

  @override
  void initState() {
    super.initState();
    _db.initDb().then((_) {
      setState(() => _ready = true);
      _reload();
    });
  }

  Future<void> _reload() async {
    final all = await _db.getAllTasks();
    final active = await _db.getActiveTasks();
    setState(() {
      _tasks = all;
      _active = active;
    });
  }

  Future<void> _add() async {
    final t = _ctrl.text.trim();
    if (t.isEmpty) return;
    await _db.addTask(t);
    _ctrl.clear();
    _reload();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = _showOnlyActive ? _active : _tasks;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Завдання 2 — SQLite'),
        actions: [
          TextButton.icon(
            icon:
                Icon(_showOnlyActive ? Icons.filter_alt : Icons.filter_alt_off),
            label: Text(_showOnlyActive ? 'Активні' : 'Всі'),
            onPressed: () => setState(() => _showOnlyActive = !_showOnlyActive),
          ),
        ],
      ),
      body: !_ready
          ? const Center(child: CircularProgressIndicator())
          : Column(children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      decoration: const InputDecoration(
                          hintText: 'Введіть задачу',
                          border: OutlineInputBorder()),
                      onSubmitted: (_) => _add(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(onPressed: _add, child: const Text('Додати')),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Всього: ${_tasks.length}  |  Активних: ${_active.length}  |  '
                  'Виконано: ${_tasks.length - _active.length}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
              const Divider(),
              Expanded(
                child: list.isEmpty
                    ? const Center(child: Text('Задач немає'))
                    : ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (_, i) {
                          final t = list[i];
                          final done = t['isDone'] == 1;
                          return ListTile(
                            leading: Checkbox(
                              value: done,
                              onChanged: (v) async {
                                await _db.toggleTask(t['id'], v!);
                                _reload();
                              },
                            ),
                            title: Text(t['title'],
                                style: TextStyle(
                                    decoration: done
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: done ? Colors.grey : null)),
                            subtitle: Text(
                                t['createdAt'].toString().substring(0, 19),
                                style: const TextStyle(fontSize: 11)),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                await _db.deleteTask(t['id']);
                                _reload();
                              },
                            ),
                          );
                        },
                      ),
              ),
            ]),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// ЗАВДАННЯ 3 — REST API
// ══════════════════════════════════════════════════════════════

class Task3Screen extends StatefulWidget {
  const Task3Screen({super.key});
  @override
  State<Task3Screen> createState() => _Task3ScreenState();
}

class _Task3ScreenState extends State<Task3Screen> {
  final _api = PostApiClient();
  String _log = '';
  bool _loading = false;

  // Заздалегідь заповнені запити — нічого вводити не треба
  static const _items = [
    _Req('GET', '/posts', 'getPosts() — отримати список постів', Colors.blue),
    _Req('GET', '/posts/1', 'getPostById(1) — отримати пост #1', Colors.teal),
    _Req('POST', '/posts', 'createPost("Нова стаття", "Текст", 1)',
        Colors.green),
    _Req('DEL', '/posts/1', 'deletePost(1) — видалити пост #1', Colors.red),
  ];

  Future<void> _call(int idx) async {
    setState(() {
      _loading = true;
      _log = '${_items[idx].method} ${_items[idx].path} ...';
    });
    try {
      late String result;
      switch (idx) {
        case 0:
          final posts = await _api.getPosts();
          result = '[\n' +
              posts
                  .take(5)
                  .map(
                      (p) => '  { "id": ${p['id']}, "title": "${p['title']}" }')
                  .join(',\n') +
              ',\n  ... (всього ${posts.length})\n]';
        case 1:
          final p = await _api.getPostById(1);
          result = '{\n'
              '  "id":     ${p['id']},\n'
              '  "userId": ${p['userId']},\n'
              '  "title":  "${p['title']}",\n'
              '  "body":   "${(p['body'] as String).substring(0, 50)}..."\n'
              '}';
        case 2:
          final p = await _api.createPost('Нова стаття', 'Текст статті', 1);
          result = '{\n'
              '  "id":     ${p['id']},\n'
              '  "title":  "${p['title']}",\n'
              '  "body":   "${p['body']}",\n'
              '  "userId": ${p['userId']}\n'
              '}';
        case 3:
          final ok = await _api.deletePost(1);
          result = 'Успішно видалено: $ok';
        default:
          result = '';
      }
      setState(() =>
          _log = '✅ ${_items[idx].method} ${_items[idx].path}\n\n$result');
    } on ApiException catch (e) {
      setState(() => _log = '❌ $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _api.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Завдання 3 — REST API')),
        body: Column(children: [
          // ─ Список запитів ─
          ...List.generate(_items.length, (i) {
            final r = _items[i];
            return Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Card(
                child: ListTile(
                  leading: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: r.color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(r.method,
                        style: TextStyle(
                            color: r.color,
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                  ),
                  title: Text(r.path,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: Text(r.desc, style: const TextStyle(fontSize: 11)),
                  trailing: FilledButton(
                    onPressed: _loading ? null : () => _call(i),
                    style: FilledButton.styleFrom(backgroundColor: r.color),
                    child: const Text('▶ Виконати'),
                  ),
                ),
              ),
            );
          }),

          if (_loading)
            const Padding(
              padding: EdgeInsets.all(8),
              child: LinearProgressIndicator(),
            ),

          // ─ Результат ─
          Expanded(
            child: _log.isEmpty
                ? const Center(
                    child: Text('Натисніть ▶ Виконати для будь-якого запиту',
                        style: TextStyle(color: Colors.grey)))
                : Padding(
                    padding: const EdgeInsets.all(12),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: SingleChildScrollView(
                        child: Text(_log,
                            style: const TextStyle(
                                fontFamily: 'monospace', fontSize: 12)),
                      ),
                    ),
                  ),
          ),
        ]),
      );
}

class _Req {
  final String method, path, desc;
  final Color color;
  const _Req(this.method, this.path, this.desc, this.color);
}
