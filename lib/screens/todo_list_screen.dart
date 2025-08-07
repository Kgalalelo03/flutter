import 'package:flutter/material.dart';
import '../models/todo.dart';
import '../services/api_service.dart';
import '../widgets/todo_item.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final ApiService _apiService = ApiService();
  List<Todo> _todos = [];
  bool _isLoading = true;
  String? _errorMessage;

  bool _showAddForm = false;
  final TextEditingController _addController = TextEditingController();

  Future<void> _loadTodos() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final todos = await _apiService.fetchTodos();
      setState(() {
        _todos = todos;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _addTodo() {
    final text = _addController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a todo')),
      );
      return;
    }

    setState(() {
      _todos.insert(
        0,
        Todo(id: DateTime.now().millisecondsSinceEpoch, userId: 0, title: text, completed: false),
      );
      _addController.clear();
      _showAddForm = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Todo added successfully')),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Todo List")),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: _loadTodos,
                        child: const Text("Retry"),
                      )
                    ],
                  )
                : Column(
                    children: [
                      if (_showAddForm)
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _addController,
                                decoration: const InputDecoration(labelText: "Enter todo"),
                              ),
                            ),
                            ElevatedButton(onPressed: _addTodo, child: const Text("Submit"))
                          ],
                        )
                      else
                        Align(
                          alignment: Alignment.centerLeft,
                          child: ElevatedButton(
                            onPressed: () => setState(() => _showAddForm = true),
                            child: const Text("Add Todo"),
                          ),
                        ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: ListView.builder(
                          itemCount: _todos.length,
                          itemBuilder: (context, index) {
                            final todo = _todos[index];
                            return TodoItem(
                              todo: todo,
                              onEdit: (newTitle) {
                                setState(() {
                                  _todos[index].title = newTitle;
                                });
                              },
                            );
                          },
                        ),
                      )
                    ],
                  ),
      ),
    );
  }
}