import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import '../services/note_storage.dart';
import '../widgets/empty_state.dart';
import '../widgets/note_tile.dart';
import '../widgets/search_field.dart';
import 'note_editor_screen.dart';

class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  final _searchController = TextEditingController();
  List<Note> _notes = [];
  bool _loading = true;
  bool _loadFailed = false;

  String get _query => _searchController.text.trim();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() => setState(() {}));
    _loadNotes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    try {
      final notes = await NoteStorage.load();
      if (!mounted) return;
      setState(() {
        _notes = notes;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  void _retry() {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    _loadNotes();
  }

  Future<void> _persist() async {
    var saved = false;
    try {
      saved = await NoteStorage.save(_notes);
    } catch (_) {
      saved = false;
    }
    if (saved || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not save your latest change')),
    );
  }

  /// Matching notes, pinned first, then newest first.
  List<Note> get _visible {
    return _notes.where((n) => n.matches(_query)).toList()
      ..sort((a, b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });
  }

  Future<void> _openEditor([Note? existing]) async {
    final result = await Navigator.of(context).push<Note>(
      MaterialPageRoute(builder: (_) => NoteEditorScreen(note: existing)),
    );
    if (result == null || !mounted) return;
    setState(() {
      final index = _notes.indexWhere((n) => n.id == result.id);
      if (index == -1) {
        _notes.add(result);
      } else {
        _notes[index] = result;
      }
    });
    // Do not let an old search hide the note that was just saved.
    if (!result.matches(_query)) _searchController.clear();
    await _persist();
  }

  void _replace(Note updated) {
    final index = _notes.indexWhere((n) => n.id == updated.id);
    if (index == -1) return;
    setState(() => _notes[index] = updated);
    _persist();
  }

  void _delete(Note note) {
    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index == -1) return;
    setState(() => _notes.removeAt(index));
    _persist();

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Deleted "${note.title}"',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          persist: false, // close automatically even though it has an action
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              if (!mounted) return;
              setState(() => _notes.insert(index, note));
              _persist();
            },
          ),
        ),
      );
  }

  Widget _buildContent() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadFailed) {
      return EmptyState(
        icon: Icons.error_outline,
        message: 'Could not load your notes.',
        actionLabel: 'Try again',
        onAction: _retry,
      );
    }

    final visible = _visible;
    if (visible.isEmpty) {
      final searching = _query.isNotEmpty;
      return EmptyState(
        icon: searching ? Icons.search_off : Icons.sticky_note_2_outlined,
        message: searching
            ? 'No notes match "$_query".'
            : 'No notes yet. Tap New Note to create one.',
        actionLabel: searching ? 'Clear search' : null,
        onAction: searching ? _searchController.clear : null,
      );
    }

    return ListView.separated(
      // Bottom space keeps the last note clear of the button.
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: visible.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final note = visible[i];
        return NoteTile(
          key: ValueKey(note.id),
          note: note,
          onTap: () => _openEditor(note),
          onToggleDone: () => _replace(note.copyWith(isDone: !note.isDone)),
          onTogglePin: () => _replace(note.copyWith(isPinned: !note.isPinned)),
          onDelete: () => _delete(note),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notes'), centerTitle: true),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: SearchField(controller: _searchController),
                ),
                Expanded(child: _buildContent()),
              ],
            ),
          ),
        ),
      ),
      // Adding is only possible once the saved notes have been loaded.
      floatingActionButton: _loading || _loadFailed
          ? null
          : FloatingActionButton.extended(
              onPressed: _openEditor,
              icon: const Icon(Icons.add),
              label: const Text('New Note'),
            ),
    );
  }
}
