import 'dart:convert';

class Task {
  String content;
  DateTime timestamp;
  bool done;

  Task({required this.content, required this.timestamp, required this.done});

  factory Task.fromJson(String jsonString) {
    Map<String, dynamic> map = json.decode(jsonString);
    return Task(
      content: map['content'],
      timestamp: DateTime.parse(map['timestamp']),
      done: map['done'],
    );
  }

  String toJson() {
    Map<String, dynamic> map = {
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'done': done,
    };
    return json.encode(map);
  }
}
