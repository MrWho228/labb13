import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/note.dart';

class NotesDatabase {
  static final NotesDatabase instance = NotesDatabase._init();
  static Database? _database;

  NotesDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('notes.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dbPath = join(docsDir.path, fileName);

    return await openDatabase(
      dbPath,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    const notesTable = '''
    CREATE TABLE notes(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      text TEXT NOT NULL,
      createdAt TEXT NOT NULL
    )
    ''';

    await db.execute(notesTable);
  }

  // CRUD

  Future<Note> create(Note note) async {
    final db = await database;
    final id = await db.insert('notes', note.toMap());
    return note.copyWith(id: id);
  }

  Future<List<Note>> getAllNotes() async {
    final db = await database;
    final result = await db.query(
      'notes',
      orderBy: 'createdAt DESC', // LIFO – останні зверху
    );
    return result.map((e) => Note.fromMap(e)).toList();
  }

  Future close() async {
    final db = _database;
    if (db != null) {
      await db.close();
    }
  }
}

// Додатковий метод copyWith для моделі
extension NoteCopy on Note {
  Note copyWith({
    int? id,
    String? text,
    DateTime? createdAt,
  }) {
    return Note(
      id: id ?? this.id,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
