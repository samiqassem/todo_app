
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';

class StorageService {
  static const String _key = 'user_tasks';

  // حفظ القائمة
  static Future<void> saveTasks(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = jsonEncode(
      tasks.map((task) => task.toMap()).toList(),
    );
    await prefs.setString(_key, encodedData);
  }

  // جلب القائمة
  static Future<List<Task>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tasksString = prefs.getString(_key);

    if (tasksString == null) return [];

    final List<dynamic> decodedData = jsonDecode(tasksString);
    return decodedData.map((item) => Task.fromMap(item)).toList();
  }
}