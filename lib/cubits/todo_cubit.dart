import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/todo_model.dart';
import '../services/firestore_service.dart';
import '../states/todo_state.dart';

class TodoCubit extends Cubit<TodoState> {
  final FirestoreService _service = FirestoreService();
  final String userId;

  TodoCubit({required this.userId}) : super(TodoLoading()) {
    _service.getTodos(userId).listen((todos) => emit(TodoLoaded(todos)));
  }


  Future<void> addTodo(String title, String desc) async {
    final todo = Todo(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: desc,
      done: false,
      userId: userId,
    );

    try {
      await _service.addTodo(todo);
    } catch (e) {
      throw Exception("Failed to add todo: $e");
    }
  }

  Future<void> editTodo(String id, String title, String desc) async {
    if (state is! TodoLoaded) return;
    final todo = (state as TodoLoaded).todos.firstWhere((t) => t.id == id);
    final updated = todo.copyWith(title: title, description: desc);

    try {
      await _service.updateTodo(updated);
    } catch (e) {
      throw Exception("Failed to update todo: $e");
    }
  }

 
  Future<void> deleteTodo(String id) async {
    try {
      await _service.deleteTodo(id);
    } catch (e) {
      throw Exception("Failed to delete todo: $e");
    }
  }

  Future<void> toggleDone(String id) async {
    if (state is! TodoLoaded) return;
    final todo = (state as TodoLoaded).todos.firstWhere((t) => t.id == id);
    final updated = todo.copyWith(done: !todo.done);

    try {
      await _service.updateTodo(updated);
    } catch (e) {
      throw Exception("Failed to update todo: $e");
    }
  }
}
