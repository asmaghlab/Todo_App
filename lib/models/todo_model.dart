class Todo {
  final String id;
  final String title;
  final String description;
  final bool done;
  final String userId; // جديد

  Todo({
    required this.id,
    required this.title,
    required this.description,
    required this.done,
    required this.userId,
  });

  Todo copyWith({
    String? title,
    String? description,
    bool? done,
  }) {
    return Todo(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      done: done ?? this.done,
      userId: userId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "title": title,
      "description": description,
      "done": done,
      "userId": userId,
    };
  }

  factory Todo.fromMap(String id, Map<String, dynamic> map) {
    return Todo(
      id: id,
      title: map["title"],
      description: map["description"],
      done: map["done"] ?? false,
      userId: map["userId"] ?? "",
    );
  }
}
