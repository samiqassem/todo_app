import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/storage_service.dart';
import '../widgets/task_tile.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> _tasks = [];
  final _taskController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTasks(); // تحميل المهام أول ما نفتح
  }

  // تحميل البيانات من الـ Service
  void _loadTasks() async {
    final savedTasks = await StorageService.loadTasks();
    setState(() {
      _tasks = savedTasks;
    });
  }

  // حفظ البيانات بعد كل تغيير
  void _updateAndSave() {
    setState(() {}); // تحديث الواجهة
    StorageService.saveTasks(_tasks); // حفظ في الذاكرة
  }

  void _addNewTask() {
    if (_taskController.text.isEmpty) return;

    setState(() {
      _tasks.add(Task(
        id: DateTime.now().toString(),
        title: _taskController.text,
      ));
    });
    _taskController.clear();
    Navigator.pop(context);
    _updateAndSave();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('قائمة مهامي ✅'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: _tasks.isEmpty
          ? Center(child: Text('ابدأ بإضافة أول مهمة لك!'))
          : ListView.builder(
        itemCount: _tasks.length,
        itemBuilder: (ctx, index) => TaskTile(
          task: _tasks[index],
          onCheckboxChanged: (val) {
            _tasks[index].isDone = val!;
            _updateAndSave();
          },
          onDelete: () {
            setState(() => _tasks.removeAt(index));
            _updateAndSave();
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddSheet(context),
        backgroundColor: Colors.teal,
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // نافذة الإضافة (BottomSheet) شكلها أشيك من الـ Dialog
  void _showAddSheet(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          top: 20, left: 20, right: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _taskController,
              decoration: InputDecoration(
                labelText: 'ما هي مهمتك القادمة؟',
                border: OutlineInputBorder(),
              ),
              autofocus: true,
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: _addNewTask,
              style: ElevatedButton.styleFrom(minimumSize: Size(double.infinity, 45)),
              child: Text('إضافة المهمة'),
            ),
            SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}