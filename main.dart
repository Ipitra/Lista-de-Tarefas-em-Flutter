import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Minha Lista',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const TodoListScreen(),
    );
  }
}

// Modelo simples que representa uma tarefa.
class Task {
  String title;
  bool isDone;

  Task({required this.title, this.isDone = false});

  // Converte a tarefa em um Map para poder salvar como JSON.
  Map<String, dynamic> toJson() => {
        'title': title,
        'isDone': isDone,
      };

  // Cria uma tarefa a partir de um Map (JSON decodificado).
  factory Task.fromJson(Map<String, dynamic> json) => Task(
        title: json['title'] as String,
        isDone: json['isDone'] as bool,
      );
}

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  static const String _storageKey = 'tasks';

  final List<Task> _tasks = [];
  final TextEditingController _taskController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  // Carrega as tarefas salvas anteriormente no SharedPreferences.
  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? savedTasks = prefs.getStringList(_storageKey);

    if (savedTasks != null) {
      setState(() {
        _tasks.clear();
        _tasks.addAll(
          savedTasks.map((taskString) => Task.fromJson(jsonDecode(taskString))),
        );
      });
    }
  }

  // Salva a lista de tarefas atual no SharedPreferences.
  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> tasksToSave =
        _tasks.map((task) => jsonEncode(task.toJson())).toList();
    await prefs.setStringList(_storageKey, tasksToSave);
  }

  // Adiciona uma nova tarefa, validando que o campo não esteja vazio.
  void _addTask() {
    final String text = _taskController.text.trim();

    if (text.isEmpty) {
      return; // Não adiciona tarefa vazia.
    }

    setState(() {
      _tasks.add(Task(title: text));
    });

    _taskController.clear();
    _saveTasks();
  }

  // Marca ou desmarca uma tarefa como concluída.
  void _toggleTask(int index) {
    setState(() {
      _tasks[index].isDone = !_tasks[index].isDone;
    });
    _saveTasks();
  }

  // Remove uma tarefa da lista.
  void _deleteTask(int index) {
    setState(() {
      _tasks.removeAt(index);
    });
    _saveTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minha Lista'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _tasks.isEmpty
                  ? const Center(
                      child: Text(
                        'Nenhuma tarefa adicionada!',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _tasks.length,
                      itemBuilder: (context, index) {
                        final task = _tasks[index];
                        return ListTile(
                          leading: Checkbox(
                            value: task.isDone,
                            onChanged: (_) => _toggleTask(index),
                          ),
                          title: Text(
                            task.title,
                            style: TextStyle(
                              decoration: task.isDone
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: task.isDone ? Colors.grey : Colors.black,
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteTask(index),
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _taskController,
                      decoration: const InputDecoration(
                        hintText: 'Digite uma nova tarefa',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _addTask(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _addTask,
                    child: const Text('Add'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
