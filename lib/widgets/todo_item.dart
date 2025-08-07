import 'package:flutter/material.dart';
import '../models/todo.dart';

class TodoItem extends StatelessWidget {
  final Todo todo;
  final Function(String)? onEdit;

  const TodoItem({super.key, required this.todo, this.onEdit});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(todo.title),
      trailing: onEdit != null
          ? IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                final controller = TextEditingController(text: todo.title);
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Edit Todo"),
                    content: TextField(controller: controller),
                    actions: [
                      TextButton(
                        onPressed: () {
                          onEdit!(controller.text);
                          Navigator.pop(context);
                        },
                        child: const Text("Save"),
                      )
                    ],
                  ),
                );
              },
            )
          : null,
    );
  }
}