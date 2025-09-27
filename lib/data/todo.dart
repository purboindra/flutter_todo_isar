import 'package:isar/isar.dart';

part 'todo.g.dart';

@collection
class Todo {
  Id id = Isar.autoIncrement;

  String? title;
  bool done = false;
  DateTime createdAt = DateTime.now();

  @Index()
  List<String> get titleWords => title == null ? [] : title!.split(' ');
}
