import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Quote {
  final int id;
  final String text;
  final String author;

  Quote({required this.id, required this.text, required this.author});

  factory Quote.fromJson(Map<String, dynamic> json) {
    return Quote(
      id: json['id'] ?? 0,
      text: json['quote'] ?? '',
      author: json['author'] ?? 'Desconhecido',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'quote': text,
    'author': author,
  };
}

class ApiService {
  static const String _baseUrl = 'https://dummyjson.com/quotes';
  static const String _cacheKey = 'cached_daily_quote';

  // Endpoint 1: Obter citação aleatória (com cache local)
  Future<Quote> getRandomQuote({bool forceRefresh = false}) async {
    final prefs = await SharedPreferences.getInstance();

    if (!forceRefresh) {
      final cached = prefs.getString(_cacheKey);
      if (cached != null) {
        return Quote.fromJson(jsonDecode(cached));
      }
    }

    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/random'))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final quote = Quote.fromJson(jsonDecode(response.body));
        await prefs.setString(_cacheKey, jsonEncode(quote.toJson()));
        return quote;
      } else {
        throw Exception('Erro HTTP: ${response.statusCode}');
      }
    } catch (e) {
      final cached = prefs.getString(_cacheKey);
      if (cached != null) {
        return Quote.fromJson(jsonDecode(cached));
      }
      rethrow;
    }
  }

  // Endpoint 2: Listar várias citações
  Future<List<Quote>> getQuotes({int limit = 20}) async {
    final response = await http
        .get(Uri.parse('$_baseUrl?limit=$limit'))
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List list = data['quotes'] ?? [];
      return list.map((item) => Quote.fromJson(item)).toList();
    } else {
      throw Exception('Erro ao carregar citações: ${response.statusCode}');
    }
  }

  // Endpoint 3: Obter uma citação específica por ID
  Future<Quote> getQuoteById(int id) async {
    final response = await http
        .get(Uri.parse('$_baseUrl/$id'))
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      return Quote.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Citação não encontrada.');
    }
  }
}