import 'package:flutter_todo_minimal/data/todo.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

late final Isar isar;

Future<void> initDB() async {
  final dir = await getApplicationDocumentsDirectory();
  isar = Isar.openSync([TodoSchema], directory: dir.path);
}
