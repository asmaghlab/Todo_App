import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/todo_cubit.dart';
import '../cubits/theme_cubit.dart';
import '../models/todo_model.dart';
import '../services/auth_service.dart';
import '../states/todo_state.dart';
import 'login.dart';

class HomeScreen extends StatelessWidget {
  final TextEditingController title = TextEditingController();
  final TextEditingController desc = TextEditingController();

  void addTodoDialog(BuildContext context) {
    title.clear();
    desc.clear();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Add Todo"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: title, decoration: InputDecoration(hintText: "Title")),
            SizedBox(height: 10),
            TextField(controller: desc, decoration: InputDecoration(hintText: "Description")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
          TextButton(
            onPressed: () async {
              if (title.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Title cannot be empty")),
                );
                return;
              }

              try {
                await context.read<TodoCubit>().addTodo(title.text.trim(), desc.text.trim());
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Todo added successfully!")),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Error saving todo: $e")),
                );
              }
            },
            child: Text("Add"),
          )
        ],
      ),
    );
  }

  void editTodoDialog(BuildContext context, Todo todo) {
    title.text = todo.title;
    desc.text = todo.description;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Edit Todo"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: title),
            SizedBox(height: 10),
            TextField(controller: desc),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
          TextButton(
            onPressed: () async {
              try {
                await context.read<TodoCubit>().editTodo(
                      todo.id,
                      title.text.trim(),
                      desc.text.trim(),
                    );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Todo updated successfully!")),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Error updating todo: $e")),
                );
              }
            },
            child: Text("Save"),
          )
        ],
      ),
    );
  }

  void logout(BuildContext context) async {
    await AuthService().signOut();
    Navigator.pushAndRemoveUntil(
        context, MaterialPageRoute(builder: (_) => LoginScreen()), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = context.watch<ThemeCubit>().state;

    return Scaffold(
      appBar: AppBar(
        title: Text("Todo List"),
        actions: [
          IconButton(
              icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
              onPressed: () => context.read<ThemeCubit>().toggleTheme()),
          IconButton(icon: Icon(Icons.logout), onPressed: () => logout(context)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => addTodoDialog(context),
        child: Icon(Icons.add),
      ),
      body: BlocBuilder<TodoCubit, TodoState>(
        builder: (context, state) {
          if (state is TodoLoaded) {
            if (state.todos.isEmpty) {
              return Center(child: Text("No todos yet"));
            }

            return ListView.builder(
              itemCount: state.todos.length,
              itemBuilder: (_, index) {
                final todo = state.todos[index];

                return Card(
                  child: ListTile(
                    leading: Checkbox(
                      value: todo.done,
                      onChanged: (_) async {
                        try {
                          await context.read<TodoCubit>().toggleDone(todo.id);
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Error updating todo: $e")),
                          );
                        }
                      },
                    ),
                    title: Text(todo.title),
                    subtitle: Text(todo.description),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                            icon: Icon(Icons.edit),
                            onPressed: () => editTodoDialog(context, todo)),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            try {
                              await context.read<TodoCubit>().deleteTodo(todo.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Todo deleted successfully")),
                              );
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Error deleting todo: $e")),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }

          return Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
