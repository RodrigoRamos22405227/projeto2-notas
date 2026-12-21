import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/note.dart';
import '../providers/note_provider.dart';
import '../services/api_service.dart';
import 'add_edit_screen.dart';
import 'detail_screen.dart';
import 'profile/profile_screen.dart';
import 'quotes_screen.dart';

class ListScreen extends StatefulWidget {
  const ListScreen({super.key});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  final ApiService _apiService = ApiService();
  Quote? _dailyQuote;
  bool _loadingQuote = true;

  @override
  void initState() {
    super.initState();
    _loadDailyQuote();
  }

  Future<void> _loadDailyQuote({bool forceRefresh = false}) async {
    setState(() => _loadingQuote = true);
    try {
      final quote = await _apiService.getRandomQuote(forceRefresh: forceRefresh);
      if (mounted) {
        setState(() {
          _dailyQuote = quote;
          _loadingQuote = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loadingQuote = false);
      }
    }
  }

  Future<void> _saveDailyQuote() async {
    if (_dailyQuote == null) return;
    final noteProvider = Provider.of<NoteProvider>(context, listen: false);
    await noteProvider.addNote(
      'Citação de ${_dailyQuote!.author}',
      '"${_dailyQuote!.text}"\n\n— ${_dailyQuote!.author}',
      'Ideias',
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Citação guardada nas tuas notas!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final noteProvider = Provider.of<NoteProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('As Minhas Notas'),
        centerTitle: true,
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.format_quote),
            tooltip: 'Explorar Citações',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const QuotesScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            tooltip: 'Perfil',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (_loadingQuote)
            const LinearProgressIndicator()
          else if (_dailyQuote != null)
            Card(
              margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          '💡 Inspiração do Dia',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.bookmark_add_outlined, size: 20),
                              tooltip: 'Guardar como nota',
                              onPressed: _saveDailyQuote,
                              visualDensity: VisualDensity.compact,
                            ),
                            IconButton(
                              icon: const Icon(Icons.refresh, size: 20),
                              tooltip: 'Nova citação',
                              onPressed: () => _loadDailyQuote(forceRefresh: true),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                      ],
                    ),
                    Text(
                      '"${_dailyQuote!.text}"',
                      style: const TextStyle(fontStyle: FontStyle.italic),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '— ${_dailyQuote!.author}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: StreamBuilder<List<Note>>(
              stream: noteProvider.notesStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Erro: ${snapshot.error}'));
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text(
                      'Ainda não tens notas. Clica no + para criar!',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                final notes = snapshot.data!;
                return ListView.builder(
                  itemCount: notes.length,
                  padding: const EdgeInsets.all(8),
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        leading: note.imageBase64 != null
                            ? const Icon(Icons.image_outlined)
                            : const Icon(Icons.note_outlined),
                        title: Text(
                          note.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          note.content,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Chip(
                          label: Text(
                            note.category,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetailScreen(note: note),
                            ),
                          );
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
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}