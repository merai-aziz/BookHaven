import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../models/book.dart';
import '../../providers/book_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/image_service.dart';

class AddBookScreen extends StatefulWidget {
  final Book? bookToEdit;

  const AddBookScreen({super.key, this.bookToEdit});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _authorController = TextEditingController();
  final TextEditingController _isbnController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _pageCountController = TextEditingController();
  final TextEditingController _publishedDateController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  
  final ImageService _imageService = ImageService();
  XFile? _selectedImage;
  Uint8List? _imageBytes;
  String? _imageBase64;
  
  int _rating = 0;
  bool _isFavorite = false;
  final List<String> _categories = [];

  bool get _isEditing => widget.bookToEdit != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _initializeFormWithBookData();
    }
  }

  void _initializeFormWithBookData() {
    final book = widget.bookToEdit!;
    _titleController.text = book.title;
    _authorController.text = book.author;
    _isbnController.text = book.isbn ?? '';
    _descriptionController.text = book.description ?? '';
    _pageCountController.text = book.pageCount.toString();
    _publishedDateController.text = book.publishedDate ?? '';
    _rating = book.rating.toInt();
    _isFavorite = book.isFavorite;
    _categories.addAll(book.categories);
    _imageBase64 = book.imageBase64;
    
    if (_imageBase64 != null) {
      _imageBytes = _imageService.base64ToImage(_imageBase64!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookProvider = Provider.of<BookProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Modifier le livre' : 'Ajouter un livre'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () => _saveBook(bookProvider, authProvider),
          ),
        ],
      ),
      body: bookProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildImageSection(),
                    const SizedBox(height: 20),
                    
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Titre *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer un titre';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    TextFormField(
                      controller: _authorController,
                      decoration: const InputDecoration(
                        labelText: 'Auteur *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer un auteur';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    TextFormField(
                      controller: _isbnController,
                      decoration: const InputDecoration(
                        labelText: 'ISBN',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _pageCountController,
                            decoration: const InputDecoration(
                              labelText: 'Nombre de pages',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _publishedDateController,
                            decoration: const InputDecoration(
                              labelText: 'Date de publication',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    _buildRatingSection(),
                    const SizedBox(height: 16),
                    
                    _buildCategoriesSection(),
                    const SizedBox(height: 16),
                    
                    Row(
                      children: [
                        Checkbox(
                          value: _isFavorite,
                          onChanged: (value) {
                            setState(() {
                              _isFavorite = value ?? false;
                            });
                          },
                        ),
                        const Text('Marquer comme favori'),
                      ],
                    ),
                    const SizedBox(height: 24),
                    
                    ElevatedButton(
                      onPressed: () => _saveBook(bookProvider, authProvider),
                      child: Text(_isEditing ? 'Modifier le livre' : 'Ajouter le livre'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildImageSection() {
    return Column(
      children: [
        Container(
          width: 150,
          height: 200,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(12),
          ),
          child: _imageBytes != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(_imageBytes!, fit: BoxFit.cover),
                )
              : _imageBase64 != null && _imageBase64!.isNotEmpty
                  ? FutureBuilder<Uint8List?>(
                      future: Future.value(_imageService.base64ToImage(_imageBase64!)),
                      builder: (context, snapshot) {
                        if (snapshot.hasData && snapshot.data != null) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(snapshot.data!, fit: BoxFit.cover),
                          );
                        }
                        return _buildPlaceholderImage();
                      },
                    )
                  : _buildPlaceholderImage(),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.photo_library),
              label: const Text('Choisir une image'),
            ),
            if (_imageBytes != null || _imageBase64 != null) ...[
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: _removeImage,
                icon: const Icon(Icons.delete),
                label: const Text('Supprimer'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ],
        ),
        if (_imageBase64 != null && _imageService.isImageTooLarge(_imageBase64!))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '⚠️ Image trop volumineuse, choisissez une image plus petite',
              style: TextStyle(
                fontSize: 12,
                color: Colors.orange[700],
              ),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }

  Widget _buildRatingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Note', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Row(
          children: List.generate(5, (index) {
            return IconButton(
              icon: Icon(
                index < _rating ? Icons.star : Icons.star_border,
                color: Colors.amber,
                size: 32,
              ),
              onPressed: () {
                setState(() {
                  _rating = index + 1;
                });
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _buildCategoriesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Catégories', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        
        Wrap(
          spacing: 8,
          children: _categories.map((category) {
            return Chip(
              label: Text(category),
              onDeleted: () {
                setState(() {
                  _categories.remove(category);
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(
                  labelText: 'Nouvelle catégorie',
                  border: OutlineInputBorder(),
                ),
                onFieldSubmitted: (value) {
                  _addCategory(value);
                },
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () {
                _addCategory(_categoryController.text);
              },
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ],
    );
  }

  void _addCategory(String category) {
    final trimmedCategory = category.trim();
    if (trimmedCategory.isNotEmpty && !_categories.contains(trimmedCategory)) {
      setState(() {
        _categories.add(trimmedCategory);
        _categoryController.clear();
      });
    }
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: Colors.grey[200],
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.photo_library, size: 40, color: Colors.grey),
            SizedBox(height: 8),
            Text('Ajouter une image', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    final image = await _imageService.pickImage();
    if (image != null) {
      final bytes = await _imageService.getImageBytes(image);
      final base64 = await _imageService.imageToBase64(image);
      
      setState(() {
        _selectedImage = image;
        _imageBytes = bytes;
        _imageBase64 = base64;
      });
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
      _imageBytes = null;
      _imageBase64 = null;
    });
  }

  Future<void> _saveBook(BookProvider bookProvider, AuthProvider authProvider) async {
    if (_formKey.currentState!.validate() && authProvider.user != null) {
      try {
        if (_imageBase64 != null && _imageService.isImageTooLarge(_imageBase64!)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Image trop volumineuse. Choisissez une image plus petite.')),
          );
          return;
        }

        final book = Book(
          title: _titleController.text,
          author: _authorController.text,
          isbn: _isbnController.text.isEmpty ? null : _isbnController.text,
          description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
          pageCount: int.tryParse(_pageCountController.text) ?? 0,
          publishedDate: _publishedDateController.text.isEmpty ? null : _publishedDateController.text,
          rating: _rating.toDouble(),
          isFavorite: _isFavorite,
          categories: _categories,
          imageBase64: _imageBase64,
          userId: authProvider.user!.uid,
          addedDate: _isEditing ? widget.bookToEdit!.addedDate : DateTime.now(),
        );

        if (_isEditing) {
          final bookToUpdate = book.copyWith(id: widget.bookToEdit!.id);
          await bookProvider.updateBook(bookToUpdate);
        } else {
          await bookProvider.addBook(book, authProvider.user!.uid);
        }
        
        if (bookProvider.error == null) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(_isEditing ? 'Livre modifié avec succès!' : 'Livre ajouté avec succès!')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur: ${bookProvider.error}')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _isbnController.dispose();
    _descriptionController.dispose();
    _pageCountController.dispose();
    _publishedDateController.dispose();
    _categoryController.dispose();
    super.dispose();
  }
}