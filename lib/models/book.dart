import 'package:cloud_firestore/cloud_firestore.dart';

class Book {
  final String? id;
  final String title;
  final String author;
  final String? isbn;
  final String? description;
  final int pageCount;
  final String? publishedDate;
  final double rating;
  final bool isFavorite;
  final List<String> categories;
  final String? imageBase64;
  final String? userId;
  final DateTime addedDate;

  Book({
    this.id,
    required this.title,
    required this.author,
    this.isbn,
    this.description,
    required this.pageCount,
    this.publishedDate,
    required this.rating,
    required this.isFavorite,
    required this.categories,
    this.imageBase64,
    this.userId,
    required this.addedDate,
  });

  factory Book.fromMap(Map<String, dynamic> map, String id) {
    DateTime parseAddedDate(dynamic date) {
      if (date is int) {
        return DateTime.fromMillisecondsSinceEpoch(date);
      } else if (date is Timestamp) {
        return date.toDate();
      } else if (date is String) {
        return DateTime.tryParse(date) ?? DateTime.now();
      } else {
        return DateTime.now();
      }
    }

    return Book(
      id: id,
      title: map['title'] ?? '',
      author: map['author'] ?? '',
      isbn: map['isbn'],
      description: map['description'],
      pageCount: (map['pageCount'] ?? 0).toInt(),
      publishedDate: map['publishedDate'],
      rating: (map['rating'] ?? 0.0).toDouble(),
      isFavorite: map['isFavorite'] ?? false,
      categories: List<String>.from(map['categories'] ?? []),
      imageBase64: map['imageBase64'],
      userId: map['userId'],
      addedDate: parseAddedDate(map['addedDate']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'isbn': isbn,
      'description': description,
      'pageCount': pageCount,
      'publishedDate': publishedDate,
      'rating': rating,
      'isFavorite': isFavorite,
      'categories': categories,
      'imageBase64': imageBase64,
      'userId': userId,
      'addedDate': addedDate.millisecondsSinceEpoch,
    };
  }

  Book copyWith({
    String? id,
    String? title,
    String? author,
    String? isbn,
    String? description,
    int? pageCount,
    String? publishedDate,
    double? rating,
    bool? isFavorite,
    List<String>? categories,
    String? imageBase64,
    String? userId,
    DateTime? addedDate,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      isbn: isbn ?? this.isbn,
      description: description ?? this.description,
      pageCount: pageCount ?? this.pageCount,
      publishedDate: publishedDate ?? this.publishedDate,
      rating: rating ?? this.rating,
      isFavorite: isFavorite ?? this.isFavorite,
      categories: categories ?? this.categories,
      imageBase64: imageBase64 ?? this.imageBase64,
      userId: userId ?? this.userId,
      addedDate: addedDate ?? this.addedDate,
    );
  }
}