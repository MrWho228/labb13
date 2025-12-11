import 'package:flutter/material.dart';
import 'db/notes_database.dart';
import 'models/note.dart';
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notes App',
      theme: ThemeData(
        primarySwatch: Colors.purple,
      ),
      home: const NotesPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}
class _NotesPageState extends State<NotesPage> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  List<Note> _notes = [];

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }
  Future<void> _loadNotes() async {
    final notes = await NotesDatabase.instance.getAllNotes();
    setState(() {
      _notes = notes;
    });
  }
  Future<void> _addNote() async {
    if (!_formKey.currentState!.validate()) return;
    final text = _controller.text.trim();
    final note = Note(
      text: text,
      createdAt: DateTime.now(),
    );
    await NotesDatabase.instance.create(note);
    _controller.clear();
    await _loadNotes();
  }
  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}.'
        '${dt.month.toString().padLeft(2, '0')}.'
        '${dt.year}, '
        '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}:'
        '${dt.second.toString().padLeft(2, '0')}';
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Demo Home Page'),
        backgroundColor: Colors.purple[200],
        centerTitle: true,
      ),
      body: Container(
        color: Colors.purple[50],
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'Enter note',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Note cannot be empty';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _addNote,
                      child: const Text('Add'),
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _notes.isEmpty
                  ? const Center(
                child: Text('No notes yet'),
              )
                  : ListView.builder(
                itemCount: _notes.length,
                itemBuilder: (context, index) {
                  final note = _notes[index];
                  return Card(
                    child: ListTile(
                      title: Text(note.text),
                      subtitle: Text(_formatDate(note.createdAt)),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
  @override
  void dispose() {
    _controller.dispose();
    NotesDatabase.instance.close();
    super.dispose();
  }
}
