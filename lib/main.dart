import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// # Data Model

/// Represents a quote with text and author.
class Quote {
  /// The text of the quote.
  final String quote;

  /// The author of the quote.
  final String author;

  /// Creates a new quote with the given text and author.
  Quote({required this.quote, required this.author});

  /// Creates a Quote instance from a JSON object.
  // TODO: extract quote information from JSON data
  factory Quote.fromJson(Map<String, dynamic> json) => Quote(
        quote: "<Citation à extraire du JSON>",
        author: "<Auteur à extraire du JSON>",
      );

  @override
  String toString() => '"$quote" — $author';
}

/// Represents a task with a title, priority, due date, note,
/// and completion status.
class Task {
  /// The unique identifier of the task.
  int? id;

  /// The title of the task.
  String title;

  /// The priority level of the task (default is 3).
  int priority;

  /// The due date of the task, if any.
  DateTime? dueDate;

  /// An optional note associated with the task.
  String? note;

  /// Whether the task is marked as completed.
  bool isDone;

  /// Creates a new task with the given properties.
  Task({
    required this.title,
    this.id,
    this.priority = 3,
    this.dueDate,
    this.note,
    this.isDone = false,
  });

  /// Converts the task to a map for database storage.
  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'priority': priority,
        'dueDate': dueDate?.toIso8601String(),
        'note': note,
        'isDone': isDone ? 1 : 0,
      };

  /// Creates a task from a map retrieved from the database.
  factory Task.fromMap(Map<String, dynamic> map) => Task(
        id: map['id'],
        title: map['title'],
        priority: map['priority'],
        dueDate:
            map['dueDate'] != null ? DateTime.tryParse(map['dueDate']) : null,
        note: map['note'],
        isDone: map['isDone'] == 1,
      );
}

/// # Helpers

/// A helper class for managing the SQLite database.
class DatabaseHelper {
  /// The singleton instance of the database helper.
  static final DatabaseHelper instance = DatabaseHelper._internal();
  DatabaseHelper._internal();

  Database? _db;

  // TODO: remove this fake DB
  static final List<Task> _fakeDb = [
    Task(
      id: 1,
      title: "Faire les courses",
      priority: 2,
      dueDate: DateTime.now().add(Duration(days: 2)),
      note: "Acheter du pain, du lait et des œufs",
      isDone: false,
    ),
    Task(
      id: 2,
      title: "Appeler le plombier",
      priority: 1,
      dueDate: null,
      note: "Fuite dans la salle de bain",
      isDone: true,
    ),
    Task(
      id: 3,
      title: "Préparer la présentation",
      priority: 3,
      dueDate: DateTime.now().add(Duration(days: 5)),
      note: null,
      isDone: false,
    ),
  ];
  // TODO: remove counter
  static int _fakeIdCounter = 3;

  /// Gets the database instance, initializing it if necessary.
  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  // Initializes the SQLite database.
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'tasks.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        return db.execute('''
          CREATE TABLE tasks(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            priority INTEGER NOT NULL,
            dueDate TEXT,
            note TEXT,
            isDone INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  /// Inserts a new task into the database.
  Future<int> insertTask(Task task) async {
    // TODO: implement task insertion into the database
    task.id = ++_fakeIdCounter;
    _fakeDb.add(task);
    return Future.value(-1);
  }

  /// Updates an existing task in the database.
  Future<int> updateTask(Task task) async {
    // TODO: implement task update in the database
    _fakeDb.removeWhere((t) => t.id == task.id);
    _fakeDb.add(task);
    return Future.value(-1);
  }

  /// Deletes a task from the database by its ID.
  Future<int> deleteTask(int id) async {
    // TODO: implement task deletion from the database
    _fakeDb.removeWhere((t) => t.id == id);
    return Future.value(-1);
  }

  /// Retrieves all tasks from the database.
  Future<List<Task>> getAllTasks() async {
    // TODO: implement retrieval of all tasks from the database
    return Future.value(_fakeDb);
  }

  /// Deletes all tasks marked as completed from the database.
  Future<int> deleteCompletedTasks() async {
    // TODO: implement deletion of completed tasks from the database
    _fakeDb.removeWhere((t) => t.isDone);
    return Future.value(-1);
  }
}

/// Provides random quotes from an external API.
class QuoteProvider {
  /// The base URL of the quotes API.
  static const String _baseUrl =
      "http://quotes-api.westeurope.cloudapp.azure.com:8080";

  /// Fetches a single quote from the API.
  ///
  /// Returns the first one in the list, or throws an Exception if none.
  static Future<Quote> fetchQuote() async {
    // TODO: implement quote fetching from API
    return Future.value(
        Quote(quote: "Citation à récupérer", author: "Auteur à récupérer"));
  }
}

/// # Entry Point

/// Application entry point.
void main() {
  runApp(ToDoApp());
}

/// # Widgets

/// The main application widget.
class ToDoApp extends StatelessWidget {
  ToDoApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'To-Do List',
        theme: ThemeData(primarySwatch: Colors.blue),
        // TODO: factorize routes in a separate class
        initialRoute: '/',
        routes: {
          '/': (context) => TaskListScreen(),
          '/about': (context) => AboutScreen(),
        },
      );
}

/// The main screen displaying the list of tasks.
class TaskListScreen extends StatefulWidget {
  TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  // Future holding the list of tasks loaded from the database.
  late Future<List<Task>> _futureTasks;

  // Future holding the quote retrieved from the API.
  final Future<Quote> _quote = QuoteProvider.fetchQuote();

  // The list of tasks currently displayed.
  List<Task> _tasks = [];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  // Loads tasks from the database and updates the state.
  void _loadTasks() {
    setState(() {
      _futureTasks = DatabaseHelper.instance.getAllTasks().then((tasks) {
        _tasks = tasks;
        return tasks;
      });
    });
  }

  // Deletes a task and reloads the task list.
  Future<void> _deleteTask(Task task) async {
    if (task.id != null) {
      await DatabaseHelper.instance.deleteTask(task.id!);
      _loadTasks();
    }
  }

  // Toggles the completion status of a task and reloads the task list.
  Future<void> _toggleDone(Task task) async {
    task.isDone = !task.isDone;
    await DatabaseHelper.instance.updateTask(task);
    _loadTasks();
  }

  // Handles menu actions such as sorting and clearing completed tasks.
  Future<void> _handleMenu(String value) async {
    // TODO: fix sorting bugs
    switch (value) {
      case "clear_done":
        await DatabaseHelper.instance.deleteCompletedTasks();
        _loadTasks();
      case "sort_date":
        _tasks.sort((a, b) {
          if (a.dueDate == null && b.dueDate == null) return 0;
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        });
      case "sort_priority":
        _tasks.sort((a, b) => b.priority.compareTo(a.priority));
      case "sort_name":
        _tasks.sort((a, b) => a.title.compareTo(b.title));
      case "about":
        await Navigator.pushNamed(this.context, '/about');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text("Mes tâches"),
          actions: [
            PopupMenuButton<String>(
              onSelected: _handleMenu,
              itemBuilder: (context) => [
                PopupMenuItem(
                    value: "clear_done",
                    child: Text("Supprimer les tâches terminées")),
                PopupMenuItem(
                    value: "sort_date", child: Text("Trier par date")),
                PopupMenuItem(
                    value: "sort_priority", child: Text("Trier par priorité")),
                PopupMenuItem(value: "sort_name", child: Text("Trier par nom")),
                PopupMenuItem(value: "about", child: Text("À propos")),
              ],
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(24.0),
              // TODO: replace by content of `_quote` Future
              child: Text("Citation et auteur à récupérer"),
            ),
            // TODO: make the list take all remaining space
            Container(
              height: 250,
              child: FutureBuilder<List<Task>>(
                future: _futureTasks,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text("Erreur : ${snapshot.error}"));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(child: Text("Aucune tâche."));
                  }

                  final tasks = snapshot.data!;
                  return ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return Dismissible(
                        key: ValueKey(task.id),
                        background: Container(
                          color: Colors.red,
                          // TODO: add an icon and text
                        ),
                        direction: DismissDirection.endToStart,
                        onDismissed: (direction) {
                          _deleteTask(task);
                        },
                        child: ListTile(
                          // TODO: strike text if done
                          title: Text(
                            task.title,
                            ),
                          // TODO: add due date, priority and note
                          trailing: Checkbox(
                            value: task.isDone,
                            onChanged: (_) => _toggleDone(task),
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => TaskFormScreen(
                                  task: task,
                                ),
                              ),
                            ).then((_) => _loadTasks());
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          // TODO: make this button horizontally centered
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TaskFormScreen(),
              ),
            );
            _loadTasks();
          },
          child: Icon(Icons.add),
        ),
      );
}

/// The screen for creating or editing a task.
class TaskFormScreen extends StatefulWidget {
  final Task? task;

  TaskFormScreen({super.key, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  int? _id;
  String _title = "";
  int _priority = 3;
  DateTime? _dueDate;
  String? _note;
  bool _isDone = false;

  @override
  void initState() {
    super.initState();
    if (widget.task != null) {
      _id = widget.task!.id;
      _title = widget.task!.title;
      _priority = widget.task!.priority;
      _dueDate = widget.task!.dueDate;
      _note = widget.task!.note;
      _isDone = widget.task!.isDone;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(_id == null ? "Nouvelle tâche" : "Modifier tâche"),
        ),
        body: Padding(
          padding: EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                TextFormField(
                  initialValue: _title,
                  decoration: InputDecoration(labelText: "Titre"),
                  validator: (value) => (value == null || value.isEmpty)
                      ? "Champ obligatoire"
                      : null,
                  onSaved: (value) => _title = value!,
                ),
                DropdownButtonFormField<int>(
                  initialValue: _priority,
                  items: List.generate(
                    5,
                    (i) => DropdownMenuItem(
                      value: i + 1,
                      child: Text("Priorité ${i + 1}"),
                    ),
                  ),
                  onChanged: (value) => setState(() {
                    _priority = value!;
                  }),
                ),
                SizedBox(height: 16),
                // TODO: give users a way to pick a date, or remove it
                Text(_dueDate == null ? "Aucune échéance" : "Échéance : ${DateFormat('dd/MM/yyyy').format(_dueDate!)}"),
                TextFormField(
                  initialValue: _note,
                  decoration: InputDecoration(labelText: "Note"),
                  onSaved: (value) => _note = value,
                ),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();

                      final newTask = Task(
                        id: _id,
                        title: _title,
                        priority: _priority,
                        dueDate: _dueDate,
                        note: _note,
                        isDone: _isDone,
                      );

                      if (_id == null) {
                        await DatabaseHelper.instance.insertTask(newTask);
                      } else {
                        await DatabaseHelper.instance.updateTask(newTask);
                      }

                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                  child: Text("Valider"),
                ),
              ],
            ),
          ),
        ),
      );
}

/// The screen displaying information about the application.
class AboutScreen extends StatelessWidget {
  AboutScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text("À propos")),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              "Application de liste de tâches.\n\n"
              "Permet de gérer vos tâches avec :\n"
              " - priorité,\n"
              " - date,\n"
              " - note.\n\n"
              "Développée en Flutter par des dieux du code.\n\n"
              "Totalement réaliste, pas du tout pour un examen.",
              textAlign: TextAlign.left,
            ),
          ),
        ),
      );
}
