import 'package:flutter/material.dart';
import 'package:flutter_todo_minimal/controller/theme_controller.dart';
import 'package:flutter_todo_minimal/data/db.dart';
import 'package:flutter_todo_minimal/data/todo.dart';
import 'package:flutter_todo_minimal/features/widgets/todo_input.dart';
import 'package:flutter_todo_minimal/features/widgets/todo_item.dart';
import 'package:isar/isar.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  List<Todo> _todos = [];
  bool _isLoading = false;

  Future<void> _addTodo(String title) async {
    setState(() {
      _isLoading = true;
    });

    final todo = Todo()..title = title;

    await isar.writeTxn(() async => await isar.todos.put(todo));

    await _getTodos();

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _toggleStatusTodo(Todo todo) async {
    todo.done = !todo.done;
    await isar.writeTxn(() async => await isar.todos.put(todo));
    await _getTodos();
  }

  Future<void> _deleteTodo(int id) async {
    await isar.writeTxn(() async {
      final success = await isar.todos.delete(id);
      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Todo berhasil dihapus!"),
              backgroundColor: Colors.green,
            ),
          );
        }
        await _getTodos();
      }
    });
  }

  Future<void> _getTodos() async {
    _todos = await isar.todos.where().findAll();
    setState(() {});
  }

  @override
  void initState() {
    _getTodos();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Todo-Minimal"),
        actions: [
          SizedBox(width: 12),

          Row(
            children: [
              Icon(Icons.light_mode),

              ValueListenableBuilder(
                valueListenable: themeModeNotifier,
                builder: (context, value, child) {
                  return Switch(
                    value: value == ThemeMode.dark,
                    onChanged: (value) {
                      themeModeNotifier.value = value
                          ? ThemeMode.dark
                          : ThemeMode.light;
                    },
                  );
                },
              ),
              Icon(Icons.dark_mode),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            TodoInput(onSubmit: (text) async => _addTodo(text)),
            SizedBox(height: 8),
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator.adaptive())
                  : _todos.isEmpty
                  ? Center(child: Text("No TODO"))
                  : ListView.separated(
                      itemBuilder: (context, index) {
                        final todo = _todos[index];
                        return TodoItem(
                          todo: todo,
                          onToggle: () async => _toggleStatusTodo(todo),
                          onDelete: () async => _deleteTodo(todo.id),
                        );
                      },
                      separatorBuilder: (context, index) => Padding(
                        padding: EdgeInsetsGeometry.symmetric(vertical: 3),
                      ),
                      itemCount: _todos.length,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
