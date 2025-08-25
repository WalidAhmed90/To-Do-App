
import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 1)
class Task extends HiveObject{

  @HiveField(0)
  String id;
  @HiveField(1)
  String title;
  @HiveField(2)
  String priority;
  @HiveField(3)
  DateTime? deadline;
  @HiveField(4)
  bool isCompleted;

  Task({
    required this.id,
    required this.title,
    required this.priority,
    this.deadline,
    this.isCompleted = false
});
}