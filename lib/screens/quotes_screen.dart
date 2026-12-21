import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/note_provider.dart';
import '../services/api_service.dart';

class QuotesScreen extends StatefulWidget {
  const QuotesScreen({super.key});

  @override
  State<QuotesScreen> createState() => _QuotesScreenState();
}

class _QuotesScreenState extends State<QuotesScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<Quote>> _quotesFuture;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _quotesFuture = _apiService.getQuotes(limit: 30);
  }

  Future<void> _saveQuoteAsNote(Quote quote) async {
    final noteProvider = Provider.of<NoteProvider>(context, listen: false);
    await noteProvider.addNote(
      'Citação de ${quote.author}',
      '"${quote.text}"\n\n— ${quote.author}',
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
    return Scaffold(
      appBar: AppBar(title: const Text('Explorar Citações')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Pesquisar por autor ou texto...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value.toLowerCase());
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Quote>>(
              future: _quotesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Erro ao carregar citações.'),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _quotesFuture = _apiService.getQuotes(limit: 30);
                            });
                          },
                          child: const Text('Tentar novamente'),
                        ),
                      ],
                    ),
                  );
                }

                final quotes = (snapshot.data ?? []).where((q) {
                  return q.text.toLowerCase().contains(_searchQuery) ||
                      q.author.toLowerCase().contains(_searchQuery);
                }).toList();

                if (quotes.isEmpty) {
                  return const Center(
                    child: Text('Nenhuma citação encontrada.'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: quotes.length,
                  itemBuilder: (context, index) {
                    final quote = quotes[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        title: Text(
                          '"${quote.text}"',
                          style: const TextStyle(fontStyle: FontStyle.italic),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text('— ${quote.author}'),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.bookmark_add_outlined),
                          tooltip: 'Guardar como nota',
                          onPressed: () => _saveQuoteAsNote(quote),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}