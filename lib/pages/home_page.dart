import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late double _deviceHeight;
  late double _deviceWidth;
  String? _newTaskContent;
  List<Task> _tasks = [];
  late SharedPreferences _prefs;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    _prefs = await SharedPreferences.getInstance();
    List<String>? tasksStringList = _prefs.getStringList('tasks');
    if (tasksStringList != null) {
      _tasks = tasksStringList.map((e) => Task.fromJson(e)).toList();
    }
    setState(() {});
  }

  Future<void> _saveTasks() async {
    List<String> tasksStringList = _tasks.map((e) => e.toJson()).toList();
    await _prefs.setStringList('tasks', tasksStringList);
  }

  @override
  Widget build(BuildContext context) {
    _deviceHeight = MediaQuery.of(context).size.height;
    _deviceWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        toolbarHeight: _deviceHeight * 0.12,
        title: const Text(
          "📝 Task Tracker",
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
      ),
      body: _tasks.isEmpty
          ? const Center(
              child: Text(
                "No tasks yet! Tap + to add one.",
                style: TextStyle(fontSize: 18, color: Colors.black54),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 10),
              itemCount: _tasks.length,
              itemBuilder: (BuildContext context, int index) {
                var task = _tasks[index];
                return Container(
                  width: _deviceWidth,
                  height: _deviceHeight * 0.12, // proportional height
                  margin: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 12,
                  ),
                  child: Card(
                    color: task.done
                        ? const Color(0xFFDFF6E1) // light professional green
                        : const Color(0xFFFEEAEA), // light professional red
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      title: Text(
                        task.content,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          decoration: task.done
                              ? TextDecoration.lineThrough
                              : null,
                          color: Colors.black87,
                        ),
                      ),
                      subtitle: Text(
                        "Created: ${task.timestamp}",
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(
                              task.done
                                  ? Icons.check_box_outlined
                                  : Icons.check_box_outline_blank_outlined,
                              color: task.done ? Colors.green : Colors.red,
                            ),
                            onPressed: () {
                              setState(() {
                                task.done = !task.done;
                              });
                              _saveTasks();
                            },
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                            onPressed: () {
                              _deleteTask(index);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _displayTaskPopup,
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _displayTaskPopup() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Add New Task!"),
          content: TextField(
            autofocus: true,
            decoration: const InputDecoration(
              labelText: "Task",
              hintText: "Enter your task...",
              iconColor: Colors.red,
            ),
            onChanged: (value) => _newTaskContent = value,
            onSubmitted: (_) => _addTask(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(onPressed: _addTask, child: const Text("Add")),
          ],
        );
      },
    );
  }

  void _addTask() {
    if (_newTaskContent != null && _newTaskContent!.trim().isNotEmpty) {
      setState(() {
        _tasks.add(
          Task(
            content: _newTaskContent!.trim(),
            timestamp: DateTime.now(),
            done: false,
          ),
        );
        _newTaskContent = null;
      });
      _saveTasks();
      Navigator.pop(context);
    }
  }

  void _deleteTask(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Task?"),
        content: const Text("Are you sure you want to delete this task?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _tasks.removeAt(index);
              });
              _saveTasks();
              Navigator.pop(ctx);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
