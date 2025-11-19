import 'package:flutter/material.dart';
import 'package:flutter_app/models/book.dart';
import 'package:flutter_app/screens/details/add_book_screen.dart';
import 'package:provider/provider.dart';
import '../../providers/book_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/book_card.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/custom_error_widget.dart';
import '../details/book_detail_screen.dart';

class MyBooksScreen extends StatefulWidget {
  const MyBooksScreen({super.key});

  @override
  State<MyBooksScreen> createState() => _MyBooksScreenState();
}

class _MyBooksScreenState extends State<MyBooksScreen> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBooks();
    });
  }

  void _loadBooks() {
    final authProvider = context.read<AuthProvider>();
    final bookProvider = context.read<BookProvider>();
    if (authProvider.user != null) {
      bookProvider.loadUserBooks(authProvider.user!.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final bookProvider = Provider.of<BookProvider>(context);

    return Scaffold(
      body: Column(
        children: [
          // En-tête avec statistiques
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                Text(
                  'Ma Bibliothèque',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatItem(
                      context,
                      bookProvider.myBooks.length.toString(),
                      'Livres',
                      Icons.library_books,
                    ),
                    _buildStatItem(
                      context,
                      bookProvider.favoriteBooks.length.toString(),
                      'Favoris',
                      Icons.favorite,
                    ),
                    _buildStatItem(
                      context,
                      _calculateTotalPages(bookProvider.myBooks),
                      'Pages',
                      Icons.menu_book,
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Liste des livres
          Expanded(
            child: bookProvider.isLoading
                ? const LoadingIndicator(message: 'Chargement de vos livres...')
                : bookProvider.error != null
                    ? CustomErrorWidget(
                        message: bookProvider.error!,
                        onRetry: _loadBooks,
                      )
                    : bookProvider.myBooks.isEmpty
                        ? _buildEmptyState()
                        : RefreshIndicator(
                            onRefresh: () async {
                              _loadBooks();
                            },
                            child: ListView.builder(
                              padding: const EdgeInsets.all(8),
                              itemCount: bookProvider.myBooks.length,
                              itemBuilder: (context, index) {
                                final book = bookProvider.myBooks[index];
                                return BookCard(
                                  book: book,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => BookDetailScreen(book: book),
                                      ),
                                    );
                                  },
                                  onFavoriteToggle: () {
                                    bookProvider.toggleFavorite(book);
                                  },
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String value, String label, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  String _calculateTotalPages(List<Book> books) {
    final total = books.fold<int>(0, (sum, book) => sum + book.pageCount);
    return total > 1000 ? '${(total / 1000).toStringAsFixed(1)}k' : total.toString();
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/reading_illustration.png',
            width: 200,
            height: 200,
          ),
          const SizedBox(height: 16),
          Text(
            'Aucun livre dans votre bibliothèque',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ajoutez votre premier livre !',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddBookScreen(),
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Ajouter un livre'),
          ),
        ],
      ),
    );
  }
}