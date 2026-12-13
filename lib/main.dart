import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const StudentAIMentorApp());
}

// ==========================================
// ১. ডাটা মডেল (Models)
// ==========================================
enum TopicStatus { notStarted, inProgress, completed, needsRevision }

class SyllabusTopic {
  String id;
  String subject;
  String chapter;
  String title;
  TopicStatus status;

  SyllabusTopic({
    required this.id,
    required this.subject,
    required this.chapter,
    required this.title,
    this.status = TopicStatus.notStarted,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'subject': subject,
        'chapter': chapter,
        'title': title,
        'status': status.index,
      };

  factory SyllabusTopic.fromJson(Map<String, dynamic> json) => SyllabusTopic(
        id: json['id'],
        subject: json['subject'],
        chapter: json['chapter'],
        title: json['title'],
        status: TopicStatus.values[json['status'] ?? 0],
      );
}

class RoutineTask {
  String id;
  String title;
  String timeSlot;
  bool isCompleted;
  bool isBreak;

  RoutineTask({
    required this.id,
    required this.title,
    required this.timeSlot,
    this.isCompleted = false,
    this.isBreak = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'timeSlot': timeSlot,
        'isCompleted': isCompleted,
        'isBreak': isBreak,
      };

  factory RoutineTask.fromJson(Map<String, dynamic> json) => RoutineTask(
        id: json['id'],
        title: json['title'],
        timeSlot: json['timeSlot'],
        isCompleted: json['isCompleted'] ?? false,
        isBreak: json['isBreak'] ?? false,
      );
}

// ==========================================
// ২. অফলাইন স্টোরেজ সার্ভিস (SharedPreferences)
// ==========================================
class StorageService {
  static const String _syllabusKey = 'ssc_syllabus_data';
  static const String _routineKey = 'daily_routine_data';
  static const String _langKey = 'app_language_bn';
  static const String _themeKey = 'app_dark_mode';

  static List<SyllabusTopic> getDefaultSyllabus() {
    return [
      SyllabusTopic(
        id: '1',
        subject: 'Physics',
        chapter: 'Ch 1: Physical Quantities',
        title: 'Measurements & Errors',
      ),
      SyllabusTopic(
        id: '2',
        subject: 'Physics',
        chapter: 'Ch 2: Motion',
        title: 'Equations of Motion',
        status: TopicStatus.completed,
      ),
      SyllabusTopic(
        id: '3',
        subject: 'General Math',
        chapter: 'Ch 3: Algebraic Expressions',
        title: 'Factorization & Formulas',
        status: TopicStatus.needsRevision,
      ),
      SyllabusTopic(
        id: '4',
        subject: 'Chemistry',
        chapter: 'Ch 3: Structure of Matter',
        title: 'Atomic Models',
        status: TopicStatus.inProgress,
      ),
      SyllabusTopic(
        id: '5',
        subject: 'English 1st',
        chapter: 'Unit 1',
        title: 'Father of the Nation',
      ),
    ];
  }

  static List<RoutineTask> getDefaultRoutine() {
    return [
      RoutineTask(
        id: '1',
        title: 'Morning Revision (Math Formulas)',
        timeSlot: '06:30 AM - 07:30 AM',
      ),
      RoutineTask(
        id: '2',
        title: 'Short Break & Breakfast',
        timeSlot: '07:30 AM - 08:30 AM',
        isBreak: true,
      ),
      RoutineTask(
        id: '3',
        title: 'Physics Chapter 2 Practice',
        timeSlot: '04:00 PM - 05:30 PM',
      ),
      RoutineTask(
        id: '4',
        title: 'Sleep Time (8 Hours Target)',
        timeSlot: '10:30 PM - 06:30 AM',
        isBreak: true,
      ),
    ];
  }

  static Future<void> saveSyllabus(List<SyllabusTopic> list) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(list.map((e) => e.toJson()).toList());
    await prefs.setString(_syllabusKey, encoded);
  }

  static Future<List<SyllabusTopic>> loadSyllabus() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_syllabusKey);
    if (data == null) return getDefaultSyllabus();
    final List decoded = jsonDecode(data);
    return decoded.map((e) => SyllabusTopic.fromJson(e)).toList();
  }

  static Future<void> saveRoutine(List<RoutineTask> list) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(list.map((e) => e.toJson()).toList());
    await prefs.setString(_routineKey, encoded);
  }

  static Future<List<RoutineTask>> loadRoutine() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_routineKey);
    if (data == null) return getDefaultRoutine();
    final List decoded = jsonDecode(data);
    return decoded.map((e) => RoutineTask.fromJson(e)).toList();
  }

  static Future<void> saveSettings(bool isBangla, bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_langKey, isBangla);
    await prefs.setBool(_themeKey, isDark);
  }

  static Future<Map<String, bool>> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'isBangla': prefs.getBool(_langKey) ?? true,
      'isDark': prefs.getBool(_themeKey) ?? false,
    };
  }

  static Future<void> resetAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_syllabusKey);
    await prefs.remove(_routineKey);
    await prefs.remove(_langKey);
    await prefs.remove(_themeKey);
  }
}

String toBnDigits(Object input, bool isBangla) {
  final str = input.toString();
  if (!isBangla) return str;
  const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const bn = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
  var out = str;
  for (int i = 0; i < 10; i++) {
    out = out.replaceAll(en[i], bn[i]);
  }
  return out;
}

// ==========================================
// ৩. মূল অ্যাপ (Main App)
// ==========================================
class StudentAIMentorApp extends StatefulWidget {
  const StudentAIMentorApp({super.key});

  @override
  State<StudentAIMentorApp> createState() => _StudentAIMentorAppState();
}

class _StudentAIMentorAppState extends State<StudentAIMentorApp> {
  bool isBangla = true;
  bool isDark = false;
  List<SyllabusTopic> syllabus = [];
  List<RoutineTask> routine = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    final settings = await StorageService.loadSettings();
    final loadedSyllabus = await StorageService.loadSyllabus();
    final loadedRoutine = await StorageService.loadRoutine();
    setState(() {
      isBangla = settings['isBangla']!;
      isDark = settings['isDark']!;
      syllabus = loadedSyllabus;
      routine = loadedRoutine;
      isLoading = false;
    });
  }

  void _toggleLanguage(bool val) {
    setState(() => isBangla = val);
    StorageService.saveSettings(isBangla, isDark);
  }

  void _toggleTheme(bool val) {
    setState(() => isDark = val);
    StorageService.saveSettings(isBangla, isDark);
  }

  void _updateSyllabus(List<SyllabusTopic> updated) {
    setState(() => syllabus = updated);
    StorageService.saveSyllabus(updated);
  }

  void _updateRoutine(List<RoutineTask> updated) {
    setState(() => routine = updated);
    StorageService.saveRoutine(updated);
  }

  Future<void> _resetAllData() async {
    await StorageService.resetAllData();
    await _initData();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Student AI Mentor',
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00695C),
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00695C),
          brightness: Brightness.dark,
        ),
      ),
      home: MainNavigationScreen(
        isBangla: isBangla,
        isDark: isDark,
        syllabus: syllabus,
        routine: routine,
        onToggleLanguage: _toggleLanguage,
        onToggleTheme: _toggleTheme,
        onUpdateSyllabus: _updateSyllabus,
        onUpdateRoutine: _updateRoutine,
        onResetData: _resetAllData,
      ),
    );
  }
}

// ==========================================
// ৪. নেভিগেশন (Bottom Navigation)
// ==========================================
class MainNavigationScreen extends StatefulWidget {
  final bool isBangla;
  final bool isDark;
  final List<SyllabusTopic> syllabus;
  final List<RoutineTask> routine;
  final ValueChanged<bool> onToggleLanguage;
  final ValueChanged<bool> onToggleTheme;
  final ValueChanged<List<SyllabusTopic>> onUpdateSyllabus;
  final ValueChanged<List<RoutineTask>> onUpdateRoutine;
  final Future<void> Function() onResetData;

  const MainNavigationScreen({
    super.key,
    required this.isBangla,
    required this.isDark,
    required this.syllabus,
    required this.routine,
    required this.onToggleLanguage,
    required this.onToggleTheme,
    required this.onUpdateSyllabus,
    required this.onUpdateRoutine,
    required this.onResetData,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  String tr(String bn, String en) => widget.isBangla ? bn : en;

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeDashboardScreen(
        isBangla: widget.isBangla,
        syllabus: widget.syllabus,
        routine: widget.routine,
        onNavigateToTab: (index) => setState(() => _selectedIndex = index),
      ),
      MyStudyScreen(
        isBangla: widget.isBangla,
        syllabus: widget.syllabus,
        onUpdateSyllabus: widget.onUpdateSyllabus,
      ),
      RoutineScreen(
        isBangla: widget.isBangla,
        routine: widget.routine,
        onUpdateRoutine: widget.onUpdateRoutine,
      ),
      AIMentorScreen(
        isBangla: widget.isBangla,
        syllabus: widget.syllabus,
        routine: widget.routine,
      ),
      WellnessSettingsScreen(
        isBangla: widget.isBangla,
        isDark: widget.isDark,
        onToggleLanguage: widget.onToggleLanguage,
        onToggleTheme: widget.onToggleTheme,
        onResetData: widget.onResetData,
      ),
    ];

    final titles = [
      tr('হোম ড্যাশবোর্ড', 'Home Dashboard'),
      tr('আমার পড়াশোনা', 'My Study'),
      tr('দৈনিক রুটিন', 'Daily Routine'),
      tr('AI মেণ্টর', 'AI Mentor'),
      tr('ওয়েলনেস ও সেটিংস', 'Wellness & Settings'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_selectedIndex]),
        centerTitle: false,
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard),
            label: tr('হোম', 'Home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book),
            label: tr('পড়াশোনা', 'Study'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.schedule_outlined),
            selectedIcon: const Icon(Icons.schedule),
            label: tr('রুটিন', 'Routine'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.psychology_outlined),
            selectedIcon: const Icon(Icons.psychology),
            label: tr('AI মেণ্টর', 'AI Mentor'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.spa_outlined),
            selectedIcon: const Icon(Icons.spa),
            label: tr('ওয়েলনেস', 'Wellness'),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// স্ক্রিন ১: হোম ড্যাশবোর্ড
// ==========================================
class HomeDashboardScreen extends StatelessWidget {
  final bool isBangla;
  final List<SyllabusTopic> syllabus;
  final List<RoutineTask> routine;
  final ValueChanged<int> onNavigateToTab;

  const HomeDashboardScreen({
    super.key,
    required this.isBangla,
    required this.syllabus,
    required this.routine,
    required this.onNavigateToTab,
  });

  String tr(String bn, String en) => isBangla ? bn : en;

  @override
  Widget build(BuildContext context) {
    final totalTopics = syllabus.length;
    final completedTopics =
        syllabus.where((t) => t.status == TopicStatus.completed).length;
    final revisionCount =
        syllabus.where((t) => t.status == TopicStatus.needsRevision).length;
    final progress = totalTopics == 0 ? 0.0 : completedTopics / totalTopics;
    final percent = (progress * 100).round();

    final completedTasks = routine.where((r) => r.isCompleted).length;
    final totalTasks = routine.length;

    final topWeak = syllabus.where((t) => t.status != TopicStatus.completed).toList()
      ..sort((a, b) => b.status.index.compareTo(a.status.index));

    final aiTip = topWeak.isEmpty
        ? tr(
            'অসাধারণ! তোমার সব অধ্যায় সম্পন্ন হয়েছে। এখন মডেল টেস্ট অনুশীলন করো।',
            'Awesome! All topics are completed. Focus on solving SSC model tests now.',
          )
        : tr(
            'আজ "${topWeak.first.subject}" বিষয়ের "${topWeak.first.title}" টপিকটি পড়া উচিত। নিয়মিত রিভিশন আত্মবিশ্বাস বাড়াবে।',
            'Focus on "${topWeak.first.title}" (${topWeak.first.subject}) today. Consistent revision boosts exam confidence.',
          );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('সিলেবাসের সামগ্রিক অগ্রগতি', 'Overall Syllabus Progress'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 8),
                Text(
                  '${toBnDigits(percent, isBangla)}% ${tr("সম্পন্ন", "Completed")} (${toBnDigits(completedTopics, isBangla)}/${toBnDigits(totalTopics, isBangla)})',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => onNavigateToTab(2),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Icon(Icons.check_circle_outline, size: 32, color: Colors.teal),
                        const SizedBox(height: 8),
                        Text(
                          '${toBnDigits(completedTasks, isBangla)}/${toBnDigits(totalTasks, isBangla)}',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tr('আজকের সম্পন্ন টাস্ক', "Today's Tasks Done"),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InkWell(
                onTap: () => onNavigateToTab(1),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Icon(Icons.refresh, size: 32, color: Colors.orange),
                        const SizedBox(height: 8),
                        Text(
                          toBnDigits(revisionCount, isBangla),
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tr('রিভিশন বাকি অধ্যায়', 'Needs Revision'),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      tr('AI মেণ্টর টিপস', 'AI Mentor Tip'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  aiTip,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => onNavigateToTab(3),
                    child: Text(tr('বিস্তারিত বিশ্লেষণ দেখো →', 'View Full Analysis →')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ==========================================
// স্ক্রিন ২: আমার পড়াশোনা
// ==========================================
class MyStudyScreen extends StatelessWidget {
  final bool isBangla;
  final List<SyllabusTopic> syllabus;
  final ValueChanged<List<SyllabusTopic>> onUpdateSyllabus;

  const MyStudyScreen({
    super.key,
    required this.isBangla,
    required this.syllabus,
    required this.onUpdateSyllabus,
  });

  String tr(String bn, String en) => isBangla ? bn : en;

  String statusLabel(TopicStatus status) {
    switch (status) {
      case TopicStatus.notStarted:
        return tr('শুরু হয়নি', 'Not Started');
      case TopicStatus.inProgress:
        return tr('চলমান', 'In Progress');
      case TopicStatus.completed:
        return tr('সম্পন্ন', 'Completed');
      case TopicStatus.needsRevision:
        return tr('রিভিশন দরকার', 'Needs Revision');
    }
  }

  Color statusColor(TopicStatus status) {
    switch (status) {
      case TopicStatus.notStarted:
        return Colors.grey;
      case TopicStatus.inProgress:
        return Colors.blue;
      case TopicStatus.completed:
        return Colors.green;
      case TopicStatus.needsRevision:
        return Colors.orange;
    }
  }

  void _showAddTopicDialog(BuildContext context) {
    final subjectCtrl = TextEditingController();
    final chapterCtrl = TextEditingController();
    final titleCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('নতুন টপিক যোগ করো', 'Add New Topic')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: subjectCtrl,
                decoration: InputDecoration(
                  labelText: tr('বিষয়ের নাম (যেমন: Physics)', 'Subject (e.g. Physics)'),
                ),
              ),
              TextField(
                controller: chapterCtrl,
                decoration: InputDecoration(
                  labelText: tr('অধ্যায় (যেমন: অধ্যায় ৪)', 'Chapter (e.g. Ch 4)'),
                ),
              ),
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  labelText: tr('টপিকের নাম', 'Topic Title'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr('বাতিল', 'Cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              if (subjectCtrl.text.trim().isEmpty || titleCtrl.text.trim().isEmpty) {
                return;
              }
              final newTopic = SyllabusTopic(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                subject: subjectCtrl.text.trim(),
                chapter: chapterCtrl.text.trim().isEmpty
                    ? tr('সাধারণ অধ্যায়', 'General')
                    : chapterCtrl.text.trim(),
                title: titleCtrl.text.trim(),
              );
              onUpdateSyllabus([...syllabus, newTopic]);
              Navigator.pop(ctx);
            },
            child: Text(tr('সংরক্ষণ', 'Save')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: syllabus.isEmpty
          ? Center(child: Text(tr('কোনো টপিক নেই। নতুন টপিক যোগ করো।', 'No topics yet.')))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
              itemCount: syllabus.length,
              itemBuilder: (context, index) {
                final topic = syllabus[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: statusColor(topic.status).withAlpha(38),
                      child: Icon(Icons.book, color: statusColor(topic.status)),
                    ),
                    title: Text(
                      topic.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('${topic.subject} • ${topic.chapter}'),
                    trailing: DropdownButton<TopicStatus>(
                      value: topic.status,
                      underline: const SizedBox(),
                      items: TopicStatus.values.map((st) {
                        return DropdownMenuItem(
                          value: st,
                          child: Text(
                            statusLabel(st),
                            style: TextStyle(color: statusColor(st), fontSize: 13),
                          ),
                        );
                      }).toList(),
                      onChanged: (newStatus) {
                        if (newStatus == null) return;
                        final updated = List<SyllabusTopic>.from(syllabus);
                        updated[index] = SyllabusTopic(
                          id: topic.id,
                          subject: topic.subject,
                          chapter: topic.chapter,
                          title: topic.title,
                          status: newStatus,
                        );
                        onUpdateSyllabus(updated);
                      },
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTopicDialog(context),
        icon: const Icon(Icons.add),
        label: Text(tr('+ টপিক যোগ করো', '+ Add Topic')),
      ),
    );
  }
}

// ==========================================
// স্ক্রিন ৩: দৈনিক রুটিন
// ==========================================
class RoutineScreen extends StatelessWidget {
  final bool isBangla;
  final List<RoutineTask> routine;
  final ValueChanged<List<RoutineTask>> onUpdateRoutine;

  const RoutineScreen({
    super.key,
    required this.isBangla,
    required this.routine,
    required this.onUpdateRoutine,
  });

  String tr(String bn, String en) => isBangla ? bn : en;

  void _showAddRoutineDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final timeCtrl = TextEditingController();
    bool isBreak = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(tr('নতুন রুটিন যোগ করো', 'Add Routine Task')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: tr('কাজের বিবরণ', 'Task Title'),
                  ),
                ),
                TextField(
                  controller: timeCtrl,
                  decoration: InputDecoration(
                    labelText: tr('সময় (যেমন: 08:00 PM - 09:30 PM)', 'Time Slot'),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(tr('এটি কি বিরতি/ঘুমের সময়?', 'Is this a break/sleep?')),
                  value: isBreak,
                  onChanged: (val) => setDialogState(() => isBreak = val),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(tr('বাতিল', 'Cancel')),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) return;
                final newTask = RoutineTask(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  title: titleCtrl.text.trim(),
                  timeSlot: timeCtrl.text.trim().isEmpty
                      ? tr('কাস্টম সময়', 'Custom Time')
                      : timeCtrl.text.trim(),
                  isBreak: isBreak,
                );
                onUpdateRoutine([...routine, newTask]);
                Navigator.pop(ctx);
              },
              child: Text(tr('যোগ করো', 'Add')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
        itemCount: routine.length,
        itemBuilder: (context, index) {
          final task = routine[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: CheckboxListTile(
              value: task.isCompleted,
              onChanged: (val) {
                final updated = List<RoutineTask>.from(routine);
                updated[index] = RoutineTask(
                  id: task.id,
                  title: task.title,
                  timeSlot: task.timeSlot,
                  isCompleted: val ?? false,
                  isBreak: task.isBreak,
                );
                onUpdateRoutine(updated);
              },
              title: Text(
                task.title,
                style: TextStyle(
                  decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Row(
                children: [
                  Icon(
                    task.isBreak ? Icons.coffee : Icons.menu_book,
                    size: 16,
                    color: task.isBreak ? Colors.orange : Colors.teal,
                  ),
                  const SizedBox(width: 6),
                  Text(task.timeSlot),
                ],
              ),
              secondary: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                onPressed: () {
                  final updated = List<RoutineTask>.from(routine)..removeAt(index);
                  onUpdateRoutine(updated);
                },
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddRoutineDialog(context),
        icon: const Icon(Icons.add_alarm),
        label: Text(tr('নতুন রুটিন', 'Add Routine')),
      ),
    );
  }
}

// ==========================================
// স্ক্রিন ৪: AI মেণ্টর
// ==========================================
class AIMentorScreen extends StatelessWidget {
  final bool isBangla;
  final List<SyllabusTopic> syllabus;
  final List<RoutineTask> routine;

  const AIMentorScreen({
    super.key,
    required this.isBangla,
    required this.syllabus,
    required this.routine,
  });

  String tr(String bn, String en) => isBangla ? bn : en;

  int _priorityScore(SyllabusTopic topic) {
    int score = 0;
    if (topic.status == TopicStatus.needsRevision) score += 100;
    if (topic.status == TopicStatus.inProgress) score += 60;
    if (topic.status == TopicStatus.notStarted) score += 40;
    final sub = topic.subject.toLowerCase();
    if (sub.contains('math') || sub.contains('physics') || sub.contains('chemistry')) {
      score += 15;
    }
    return score;
  }

  String _getReason(SyllabusTopic topic) {
    if (topic.status == TopicStatus.needsRevision) {
      return tr(
        'এটি "রিভিশন দরকার" হিসেবে চিহ্নিত আছে। পরীক্ষা কাছাকাছি এলে ভুলে যাওয়া রোধে এটি সবার আগে রিভিশন করা জরুরি।',
        'Marked as "Needs Revision". Reviewing this first prevents forgetting key concepts.',
      );
    }
    if (topic.status == TopicStatus.inProgress) {
      return tr(
        'টপিকটি বর্তমানে চলমান আছে। অর্ধেক পড়া শেষ না করে পরবর্তী অধ্যায়ে গেলে ধারাবাহিকতা নষ্ট হতে পারে।',
        'Currently in progress. Completing ongoing topics keeps study continuity strong.',
      );
    }
    return tr(
      'এটি এখনো শুরু করা হয়নি। "${topic.subject}" বিষয়ের ভিত্তি মজবুত করতে দ্রুত শুরু করা উচিত।',
      'Not started yet. Starting early ensures solid preparation in ${topic.subject}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingTopics = syllabus
        .where((t) => t.status != TopicStatus.completed)
        .toList()
      ..sort((a, b) => _priorityScore(b).compareTo(_priorityScore(a)));

    final topFive = pendingTopics.take(5).toList();
    final pendingStudyRoutine =
        routine.where((r) => !r.isBreak && !r.isCompleted).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: Theme.of(context).colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('অফলাইন AI বিশ্লেষণ রিপোর্ট', 'Offline AI Analysis Report'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  tr(
                    'তোমার সিলেবাস ও রুটিন বিশ্লেষণ করে শীর্ষ ${toBnDigits(topFive.length, isBangla)}টি অগ্রাধিকারযোগ্য টপিক বাছাই করা হয়েছে। আজকের রুটিনে এখনো ${toBnDigits(pendingStudyRoutine, isBangla)}টি পড়ার কাজ বাকি আছে।',
                    'Based on your syllabus & routine, here are the top ${topFive.length} priority topics. You have $pendingStudyRoutine study tasks remaining today.',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (topFive.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  tr(
                    'সব টপিক সম্পন্ন হয়েছে! চমৎকার প্রস্তুতি চলছে।',
                    'All syllabus topics are completed! Great preparation.',
                  ),
                ),
              ),
            ),
          )
        else
          ...List.generate(topFive.length, (i) {
            final topic = topFive[i];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 14,
                          child: Text(toBnDigits(i + 1, isBangla)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${topic.subject} — ${topic.title}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${tr("অধ্যায়:", "Chapter:")} ${topic.chapter}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${tr("কেন আগে পড়বে:", "Why first:")} ${_getReason(topic)}',
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}

// ==========================================
// স্ক্রিন ৫: ওয়েলনেস ও সেটিংস
// ==========================================
class WellnessSettingsScreen extends StatelessWidget {
  final bool isBangla;
  final bool isDark;
  final ValueChanged<bool> onToggleLanguage;
  final ValueChanged<bool> onToggleTheme;
  final Future<void> Function() onResetData;

  const WellnessSettingsScreen({
    super.key,
    required this.isBangla,
    required this.isDark,
    required this.onToggleLanguage,
    required this.onToggleTheme,
    required this.onResetData,
  });

  String tr(String bn, String en) => isBangla ? bn : en;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.bedtime_outlined, color: Colors.indigo),
            title: Text(tr('৭-৮ ঘণ্টা ঘুমের পরামর্শ', '7-8 Hours Sleep Guide')),
            subtitle: Text(
              tr(
                'ভালো ফলাফলের জন্য প্রতিদিন অন্তত ৭-৮ ঘণ্টা গভীর ঘুম প্রয়োজন। এটি স্মৃতিশক্তি শক্তিশালী করে।',
                'At least 7-8 hours of quality sleep daily boosts memory retention and focus.',
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.self_improvement, color: Colors.teal),
            title: Text(tr('পরীক্ষার চাপ নিয়ন্ত্রণ', 'Exam Stress Management')),
            subtitle: Text(
              tr(
                'প্রতি ৪৫-৫০ মিনিট পড়ার পর ৫-১০ মিনিট বিরতি নাও, পর্যাপ্ত পানি পান করো এবং গভীর শ্বাস-প্রশ্বাসের ব্যায়াম করো।',
                'Take a 5-10 min break every 45-50 mins of study, stay hydrated, and practice deep breathing.',
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.privacy_tip_outlined, color: Colors.green),
            title: Text(tr('প্রাইভেসি নীতিমালা', 'Privacy Policy')),
            subtitle: Text(
              tr(
                'এই অ্যাপটি ১০০% অফলাইন। তোমার কোনো ব্যক্তিগত তথ্য বা পড়ার ডাটা সার্ভারে পাঠানো হয় না; সবকিছু শুধু তোমার ফোনেই নিরাপদ থাকে।',
                'This app is 100% offline. No personal or study data leaves your device.',
              ),
            ),
          ),
        ),
        const Divider(height: 32),
        SwitchListTile(
          secondary: const Icon(Icons.dark_mode_outlined),
          title: Text(tr('ডার্ক মোড (Dark Mode)', 'Dark Mode')),
          value: isDark,
          onChanged: onToggleTheme,
        ),
        SwitchListTile(
          secondary: const Icon(Icons.language),
          title: Text(tr('ভাষা: বাংলা / English', 'Language: Bangla / English')),
          subtitle: Text(isBangla ? 'বর্তমান ভাষা: বাংলা' : 'Current: English'),
          value: isBangla,
          onChanged: onToggleLanguage,
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
          icon: const Icon(Icons.restore),
          label: Text(tr('সব ডাটা রিসেট করো', 'Reset All Data')),
          onPressed: () {
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(tr('নিশ্চিত করো', 'Confirm Reset')),
                content: Text(
                  tr(
                    'তুমি কি নিশ্চিত যে সব সিলেবাস ও রুটিন ডাটা ডিফল্ট অবস্থায় ফিরিয়ে নিতে চাও?',
                    'Are you sure you want to reset all syllabus and routine data to default?',
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(tr('না', 'No')),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(ctx);
                      await onResetData();
                    },
                    child: Text(tr('হ্যাঁ, রিসেট করো', 'Yes, Reset')),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
