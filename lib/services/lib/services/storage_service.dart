import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_models.dart';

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
