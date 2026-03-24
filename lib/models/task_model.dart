enum RepeatType { none, daily, weekly, monthly }

class Task {
  String id;
  String title;
  String description;
  DateTime dateTime;
  bool isDone;
  RepeatType repeat; // 🔁 new field

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.dateTime,
    this.isDone = false,
    this.repeat = RepeatType.none,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dateTime': dateTime.toIso8601String(),
      'isDone': isDone,
      'repeat': repeat.name,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      dateTime: DateTime.parse(map['dateTime']),
      isDone: map['isDone'],
      repeat: RepeatType.values.firstWhere(
            (e) => e.name == (map['repeat'] ?? 'none'),
        orElse: () => RepeatType.none,
      ),
    );
  }
}
