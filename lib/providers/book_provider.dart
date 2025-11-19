import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/book.dart';
import '../services/api_service.dart';

class BookProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ApiService _apiService = ApiService();

  List<Book> _myBooks = [];
  List<Book> _discoveredBooks = [];
  List<Book> _favoriteBooks = [];
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;

  List<Book> get myBooks => _myBooks;
  List<Book> get discoveredBooks => _discoveredBooks;
  List<Book> get favoriteBooks => _favoriteBooks;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isInitialized => _isInitialized;

  Future<void> loadUserBooks(String userId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final querySnapshot = await _firestore
          .collection('books')
          .where('userId', isEqualTo: userId)
          .orderBy('addedDate', descending: true)
          .get();

      _myBooks = querySnapshot.docs
          .map((doc) => Book.fromMap(doc.data(), doc.id))
          .toList();

      _favoriteBooks = _myBooks.where((book) => book.isFavorite).toList();
      
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = "Erreur lors du chargement des livres";
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> discoverBooks(String query) async {
    try {
      _isLoading = true;
      notifyListeners();

      _discoveredBooks = await _apiService.searchBooks(query);
      
      _isLoading = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = "Erreur lors de la recherche de livres";
      notifyListeners();
    }
  }

  Future<void> addBook(Book book, String userId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final bookWithUser = book.copyWith(
        userId: userId,
        addedDate: DateTime.now(),
      );
      
      await _firestore.collection('books').add(bookWithUser.toMap());
      
      await Future.delayed(const Duration(milliseconds: 500));
      
      await loadUserBooks(userId);
      
    } catch (e) {
      _isLoading = false;
      _error = "Erreur lors de l'ajout du livre: $e";
      notifyListeners();
      rethrow;
    }
  }

  Future<void> toggleFavorite(Book book) async {
    try {
      if (book.id != null) {
        await _firestore.collection('books').doc(book.id).update({
          'isFavorite': !book.isFavorite,
        });
        
        if (book.userId != null) {
          await loadUserBooks(book.userId!);
        }
      }
    } catch (e) {
      _error = "Erreur lors de la mise à jour des favoris";
      notifyListeners();
    }
  }

  Future<void> deleteBook(String bookId, String userId) async {
    try {
      await _firestore.collection('books').doc(bookId).delete();
      await loadUserBooks(userId);
    } catch (e) {
      _error = "Erreur lors de la suppression du livre";
      notifyListeners();
    }
  }

  Future<void> updateBook(Book book) async {
    try {
      if (book.id != null) {
        await _firestore.collection('books').doc(book.id).update(book.toMap());
        
        if (book.userId != null) {
          await loadUserBooks(book.userId!);
        }
      }
    } catch (e) {
      _error = "Erreur lors de la mise à jour du livre";
      notifyListeners();
    }
  }

  Book? getBookById(String bookId) {
    try {
      return _myBooks.firstWhere((book) => book.id == bookId);
    } catch (e) {
      return null;
    }
  }

  List<Book> searchMyBooks(String query) {
    if (query.isEmpty) return _myBooks;
    
    final lowercaseQuery = query.toLowerCase();
    return _myBooks.where((book) {
      return book.title.toLowerCase().contains(lowercaseQuery) ||
             book.author.toLowerCase().contains(lowercaseQuery) ||
             book.categories.any((category) => category.toLowerCase().contains(lowercaseQuery));
    }).toList();
  }

  List<Book> getBooksByCategory(String category) {
    return _myBooks.where((book) => book.categories.contains(category)).toList();
  }

  List<String> getUniqueCategories() {
    final allCategories = _myBooks.expand((book) => book.categories).toList();
    return allCategories.toSet().toList();
  }

  int getTotalBooksCount() {
    return _myBooks.length;
  }

  int getFavoriteBooksCount() {
    return _favoriteBooks.length;
  }

  int getTotalPagesRead() {
    return _myBooks.fold<int>(0, (sum, book) => sum + book.pageCount);
  }

  double getAverageRating() {
    if (_myBooks.isEmpty) return 0.0;
    final totalRating = _myBooks.fold<double>(0.0, (sum, book) => sum + book.rating);
    return totalRating / _myBooks.length;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearDiscoveredBooks() {
    _discoveredBooks.clear();
    notifyListeners();
  }

  void resetState() {
    _myBooks.clear();
    _discoveredBooks.clear();
    _favoriteBooks.clear();
    _isLoading = false;
    _error = null;
    _isInitialized = false;
    notifyListeners();
  }
}