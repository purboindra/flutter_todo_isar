import 'package:flutter/material.dart';
import 'package:flutter_todo_minimal/data/todo.dart';
import 'package:intl/intl.dart';

class TodoItem extends StatelessWidget {
  const TodoItem({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onDelete,
  });

  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(todo.id),
      child: ListTile(
        title: Text(
          todo.title!,
          style: TextStyle(
            decoration: todo.done ? TextDecoration.lineThrough : null,
          ),
        ),
        leading: Checkbox(value: todo.done, onChanged: (_) => onToggle()),
        trailing: IconButton(
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
        ),
        subtitle: Text(
          DateFormat("dd, MMM yyyy HH:mm").format(todo.createdAt),
          style: TextStyle(fontSize: 13, color: Colors.grey),
        ),
      ),
    );
  }
}
