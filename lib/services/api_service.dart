import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/book.dart';

class ApiService {
  static const String _baseUrl = 'https://www.googleapis.com/books/v1/volumes';

  Future<List<Book>> searchBooks(String query) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl?q=$query&maxResults=20&langRestrict=fr'));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final items = data['items'] as List?;
        
        if (items != null) {
          final books = items.map((item) => _parseBook(item)).where((book) => book != null).cast<Book>().toList();
          return books;
        }
      }
      return [];
    } catch (e) {
      throw Exception('Erreur lors de la recherche: $e');
    }
  }

  Book? _parseBook(Map<String, dynamic> item) {
    try {
      final volumeInfo = item['volumeInfo'];
      final saleInfo = item['saleInfo'];
      
      final title = volumeInfo['title'] ?? 'Titre inconnu';
      final authors = volumeInfo['authors'] as List?;
      final author = authors != null && authors.isNotEmpty ? authors[0] : 'Auteur inconnu';
      
      // Gestion de l'image de couverture
      String? imageBase64;
      if (volumeInfo['imageLinks'] != null) {
        final coverUrl = volumeInfo['imageLinks']?['thumbnail']?.replaceAll('http://', 'https://') ?? '';
        // On ne stocke pas l'URL mais on pourrait télécharger l'image et la convertir en base64
        // Pour l'instant, on laisse imageBase64 null pour les livres de l'API
      }
      
      // Gestion des catégories
      List<String> categories = [];
      if (volumeInfo['categories'] != null) {
        categories = List<String>.from(volumeInfo['categories']);
      }
      
      return Book(
        title: title,
        author: author,
        description: volumeInfo['description'] ?? 'Aucune description disponible',
        imageBase64: imageBase64, // ✅ Utilise imageBase64 au lieu de coverUrl
        pageCount: volumeInfo['pageCount']?.toInt() ?? 0,
        publishedDate: volumeInfo['publishedDate'] ?? 'Date inconnue',
        isbn: _getIsbn(volumeInfo['industryIdentifiers']),
        categories: categories,
        rating: volumeInfo['averageRating']?.toDouble() ?? 0.0,
        isFavorite: false,
        addedDate: DateTime.now(),
      );
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lors du parsing du livre: $e');
      }
      return null;
    }
  }

  String? _getIsbn(List<dynamic>? identifiers) {
    if (identifiers == null) return null;
    
    // Priorité à l'ISBN 13
    for (final identifier in identifiers) {
      if (identifier['type'] == 'ISBN_13') {
        return identifier['identifier'];
      }
    }
    
    // Sinon prendre le premier disponible
    for (final identifier in identifiers) {
      if (identifier['type'] == 'ISBN_10') {
        return identifier['identifier'];
      }
    }
    
    return identifiers.isNotEmpty ? identifiers[0]['identifier'] : null;
  }

  Future<Book?> getBookByIsbn(String isbn) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl?q=isbn:$isbn'));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final items = data['items'] as List?;
        
        if (items != null && items.isNotEmpty) {
          return _parseBook(items[0]);
        }
      }
      return null;
    } catch (e) {
      throw Exception('Erreur lors de la recherche par ISBN: $e');
    }
  }
}