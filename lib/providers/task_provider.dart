
import 'package:flutter/cupertino.dart';
import 'package:hive/hive.dart';
import 'package:todo_app/core/hive_keys.dart';
import 'package:todo_app/data/models/task_model.dart';

class TaskProvider with ChangeNotifier{
  final Box<Task> _taskBox = Hive.box<Task>(Hivekeys.taskBox);

  List<Task> get tasks => _taskBox.values.toList();

  void addTask(Task task){
    _taskBox.put(task.id, task);
    notifyListeners();
  }

  void toggleTaskStatus(String id){
    final task = _taskBox.get(id);
    if(task != null){
      task.isCompleted = !task.isCompleted;
      task.save();
      notifyListeners();
    }
  }

  void updateTask(String id,Task newTask){
    var task = _taskBox.get(id);
    if(task != null){
      task..title = newTask.title
          ..isCompleted = newTask.isCompleted
          ..deadline = newTask.deadline
          ..priority = newTask.priority;

      task.save();
      notifyListeners();
    }
  }

  void deleteTask(String id){
    _taskBox.delete(id);
    notifyListeners();
  }
}