import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class Task {
  String title;
  bool done;

  Task({required this.title, this.done = false});
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lista de Tarefas',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const TaskPage(),
    );
  }
}

class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  final TextEditingController _controller = TextEditingController();
  final List<Task> _tasks = [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addTask() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Digite uma tarefa antes de cadastrar')),
      );
      return;
    }

    setState(() {
      _tasks.insert(0, Task(title: text));
    });

    _controller.clear();
    FocusScope.of(context).unfocus();
  }

  void _toggleTask(Task task, bool newValue) {
    setState(() {
      task.done = newValue;

      _tasks.remove(task);
      if (task.done) {
        _tasks.add(task);
      } else {
        _tasks.insert(0, task);
      }
    });
  }

  void _removeTaskAt(int index) {
    final removed = _tasks.removeAt(index);
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Tarefa "${removed.title}" removida'),
        duration: const Duration(seconds: 2),
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Tarefas'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        labelText: 'Nova tarefa',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _addTask(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _addTask,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                      child: Text('Cadastrar'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Expanded(
                child: _tasks.isEmpty
                    ? Center(
                  child: Text(
                    'Nenhuma tarefa. Adicione uma acima.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                )
                    : ListView.builder(
                  itemCount: _tasks.length,
                  itemBuilder: (context, index) {
                    final task = _tasks[index];
                    return Dismissible(
                      key: ValueKey(task.title + task.done.toString() + index.toString()),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        color: Colors.red,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) => _removeTaskAt(index),
                      child: CheckboxListTile(
                        title: Text(task.title),
                        value: task.done,
                        onChanged: (value) {
                          if (value == null) return;
                          _toggleTask(task, value);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
