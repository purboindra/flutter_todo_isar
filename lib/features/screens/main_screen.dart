import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_todo_minimal/controller/theme_controller.dart';
import 'package:flutter_todo_minimal/data/chip_status_model.dart';
import 'package:flutter_todo_minimal/data/db.dart';
import 'package:flutter_todo_minimal/data/todo.dart';
import 'package:flutter_todo_minimal/features/widgets/chip_status_widget.dart';
import 'package:flutter_todo_minimal/features/widgets/todo_input.dart';
import 'package:flutter_todo_minimal/features/widgets/todo_item.dart';
import 'package:flutter_todo_minimal/helpers/enums.dart';
import 'package:isar/isar.dart';

class Debouncer {
  final int miliseconds;
  VoidCallback? action;
  Timer? _timer;

  Debouncer({required this.miliseconds});

  void run(VoidCallback action) {
    _timer?.cancel();

    _timer = Timer(Duration(milliseconds: miliseconds), action);
  }

  void dispose() {
    _timer?.cancel();
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  List<Todo> _todos = [];
  bool _isLoading = false;

  TodoStatus _todoStatus = TodoStatus.initial;

  final TextEditingController _searchController = TextEditingController();
  final Debouncer _debouncer = Debouncer(miliseconds: 500);

  int limit = 10;
  int page = 0;

  final List<ChipStatusModel> _status = [
    ChipStatusModel(label: "All", status: TodoStatus.initial),
    ChipStatusModel(label: "Done", status: TodoStatus.done),
    ChipStatusModel(label: "Not Done", status: TodoStatus.notDone),
  ];

  Future<void> _addTodo(String title) async {
    setState(() {
      _isLoading = true;
    });

    final todo = Todo()..title = title;

    await isar.writeTxn(() async => await isar.todos.put(todo));

    await _getTodos();

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _toggleStatusTodo(Todo todo) async {
    todo.done = !todo.done;
    await isar.writeTxn(() async => await isar.todos.put(todo));
    await _getTodos();
  }

  Future<void> _deleteTodo(int id) async {
    await isar.writeTxn(() async {
      final success = await isar.todos.delete(id);
      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Todo berhasil dihapus!"),
              backgroundColor: Colors.green,
            ),
          );
        }
        await _getTodos();
      }
    });
  }

  Future<void> _getTodos({String? query}) async {
    _isLoading = true;

    setState(() {});

    final safePage = (page <= 1) ? 1 : page;
    final offset = (safePage - 1) * limit;

    _todos = query != null
        ? await isar.todos
              .filter()
              .titleContains(query, caseSensitive: false)
              .findAll()
        : await isar.todos.where().offset(offset).limit(limit).findAll();

    _isLoading = false;

    setState(() {});
  }

  Future<void> performSearch(String query) async {
    await _getTodos(query: query);
  }

  Future<void> onToggleStatus(TodoStatus status) async {
    _todoStatus = status;

    if (status != TodoStatus.initial) {
      final isDone = status == TodoStatus.done;
      _todos = await isar.todos.filter().doneEqualTo(isDone).findAll();
    } else {
      await _getTodos();
    }

    setState(() {});
  }

  Future<void> addBatchesTodo() async {
    for (int i = 0; i < 50; i++) {
      final title = "Todo ke: $i";
      final todo = Todo()..title = title;
      await isar.writeTxn(() async => await isar.todos.put(todo));
    }
  }

  void onPaginationTap(String type) async {
    if (type == "next") {
      page += 1;
    } else {
      if (page == 0) return;
      page -= 1;
    }

    await _getTodos();
  }

  @override
  void initState() {
    _getTodos();
    _searchController.addListener(() {
      _debouncer.run(() async => await performSearch(_searchController.text));
    });
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () {
                      onPaginationTap("prev");
                    },
                    icon: Icon(Icons.chevron_left, size: 24),
                  ),
                  Text("${page + 1}"),
                  IconButton(
                    onPressed: () => onPaginationTap("next"),
                    icon: Icon(Icons.chevron_right, size: 24),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      appBar: AppBar(
        title: Text("Todo-Minimal"),
        actions: [
          SizedBox(width: 12),

          Row(
            children: [
              Icon(Icons.light_mode),

              ValueListenableBuilder(
                valueListenable: themeModeNotifier,
                builder: (context, value, child) {
                  return Switch(
                    value: value == ThemeMode.dark,
                    onChanged: (value) {
                      themeModeNotifier.value = value
                          ? ThemeMode.dark
                          : ThemeMode.light;
                    },
                  );
                },
              ),
              Icon(Icons.dark_mode),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// SEARCH INPUT
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: "Ketikkan judul todo",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(),
                  ),
                  suffixIcon: Icon(Icons.search, size: 18),
                ),
              ),

              TodoInput(onSubmit: (text) async => _addTodo(text)),

              /// SORT BY STATUS
              SizedBox(
                height: 48,
                child: Row(
                  children: List.generate(_status.length, (index) {
                    final isSelect = _status[index].status == _todoStatus;
                    return ChipStatusWidget(
                      onTap: () => onToggleStatus(_status[index].status),
                      status: _status[index],
                      isSelect: isSelect,
                    );
                  }),
                ),
              ),
              SizedBox(height: 8),
              Expanded(
                child: _isLoading
                    ? Center(child: CircularProgressIndicator.adaptive())
                    : _todos.isEmpty
                    ? Center(child: Text("No TODO"))
                    : ListView.separated(
                        itemBuilder: (context, index) {
                          final todo = _todos[index];
                          return TodoItem(
                            todo: todo,
                            onToggle: () async => _toggleStatusTodo(todo),
                            onDelete: () async => _deleteTodo(todo.id),
                          );
                        },
                        separatorBuilder: (context, index) => Padding(
                          padding: EdgeInsetsGeometry.symmetric(vertical: 3),
                        ),
                        itemCount: _todos.length,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
