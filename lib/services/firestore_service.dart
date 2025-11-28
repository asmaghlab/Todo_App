import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/todo_model.dart';

class FirestoreService {
  final CollectionReference todosRef =
      FirebaseFirestore.instance.collection("todos");

  Future<void> addTodo(Todo todo) async {
    await todosRef.doc(todo.id).set(todo.toMap());
  }

  Future<void> updateTodo(Todo todo) async {
    await todosRef.doc(todo.id).update(todo.toMap());
  }

  Future<void> deleteTodo(String id) async {
    await todosRef.doc(id).delete();
  }

  Stream<List<Todo>> getTodos(String userId) {
    return todosRef.where("userId", isEqualTo: userId).snapshots().map(
      (snapshot) {
        return snapshot.docs
            .map((doc) => Todo.fromMap(doc.id, doc.data() as Map<String, dynamic>))
            .toList();
      },
    );
  }
}
