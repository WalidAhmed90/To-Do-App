import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:todo_app/providers/task_provider.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/task_model.dart';


class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen>
    with SingleTickerProviderStateMixin {
  final List<Task> _task = [];
  late TabController _tabController;

  final TextEditingController _controller = TextEditingController();
  String _selectPriority = "Low";
  DateTime? _selectDate;


  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  void _showAddTaskDialog(BuildContext context, {Task? task}) {
    final provider = Provider.of<TaskProvider>(context, listen: false);

    _controller.text = task?.title ?? "";
    _selectPriority = task?.priority ?? "Low";
    _selectDate = task?.deadline;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(task == null ? "Add Task" : "Edit Task"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: _controller,
                decoration: InputDecoration(labelText: 'Task Title'),
              ),
              SizedBox(height: 12),
              DropdownButton<String>(
                value: _selectPriority,
                isExpanded: true,
                items: ["Low", "Medium", "High"]
                    .map(
                      (p) => DropdownMenuItem(
                    value: p,
                    child: Text("Priority: $p"),
                  ),
                )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectPriority = value!;
                  });
                },
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    _selectDate == null
                        ? "No deadline"
                        : _selectDate!.toLocal().toString().split(' ')[0],
                  ),
                  Spacer(),
                  IconButton(
                    icon: Icon(Icons.calendar_month),
                    onPressed: () async {
                      DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() {
                          _selectDate = picked;
                        });
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (_controller.text.isEmpty) return;
              if (task == null) {
                provider.addTask(Task(
                  title: _controller.text,
                  priority: _selectPriority,
                  deadline: _selectDate,
                 id : const Uuid().v4(),
                ));
              } else {
                provider.updateTask(
                  task.id,
                 Task(
                 id: task.id, title: _controller.text, priority: _selectPriority, deadline: _selectDate)
                );
              }
              _controller.clear();
              _selectPriority = "Low";
              _selectDate = null;
              Navigator.pop(context);
            },
            child: Text(task == null ? "Add" : "Save"),
          ),
        ],
      ),
    );
  }

  List<Task> _filterTasks(int tabIndex, List<Task> allTasks) {
    if (tabIndex == 1) {
      return allTasks.where((t) => t.isCompleted).toList();
    } else if (tabIndex == 2) {
      return allTasks.where((t) => !t.isCompleted).toList();
    }

    return allTasks;
  }


  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TaskProvider>(context);
    final tasks = provider.tasks;

    return Scaffold(
      appBar: AppBar(
        title: Text("To-Do List"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "All"),
            Tab(text: "Completed"),
            Tab(text: "Pending"),
          ],
        ),
      ),
      body: TabBarView(controller: _tabController, children: [
        _buildTaskList(context,0, tasks),
        _buildTaskList(context,1, tasks),
        _buildTaskList(context,2, tasks)
      ]),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskDialog(context),
        child: Icon(Icons.add),
      ),
    );
  }

  Widget _buildTaskList(BuildContext context,int tabIndex, List<Task> tasks) {
    final provider = Provider.of<TaskProvider>(context, listen: false);
    final filtered = _filterTasks(tabIndex, tasks);

    if (filtered.isEmpty) {
      return Center(child: Text("No Task here!"));
    }

    return ListView.builder(
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final task = filtered[index];
        return Card(
          margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Dismissible(
            key: Key(task.deadline.toString() + index.toString()),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Colors.red,
              alignment: Alignment.centerRight,
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Icon(Icons.delete, color: Colors.white),
            ),
              onDismissed: (_) => provider.deleteTask(task.id) ,
            child: ListTile(
                leading: Checkbox(
                  value: task.isCompleted,
                  onChanged: (val) => provider.toggleTaskStatus(task.id),
                ),
                title: Text(
                  task.title,
                  style: TextStyle(
                    decoration: task.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Priority: ${task.priority}"),
                    if(task.deadline != null)
                      Text("Deadline: ${task.deadline!.toLocal().toString().split(" ")[0]}")
                  ],
                ),
                trailing: IconButton(onPressed:() {
                  _showAddTaskDialog(context, task: task);
                }, icon: Icon(Icons.edit))
            ),
          ),
        );
      },
    );
  }
}

