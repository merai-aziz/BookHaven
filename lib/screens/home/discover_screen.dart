import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/book_provider.dart';
import '../../widgets/book_card.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/custom_error_widget.dart';
import '../details/book_detail_screen.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> with AutomaticKeepAliveClientMixin {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _searchBooks() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      final bookProvider = context.read<BookProvider>();
      bookProvider.discoverBooks(query);
      _focusNode.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookProvider = Provider.of<BookProvider>(context);

    return Scaffold(
      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              focusNode: _focusNode,
              decoration: InputDecoration(
                hintText: 'Rechercher un livre, un auteur...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _focusNode.unfocus();
                    bookProvider.clearDiscoveredBooks();
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              onSubmitted: (_) => _searchBooks(),
            ),
          ),
          
          // Résultats de recherche
          Expanded(
            child: bookProvider.isLoading
                ? const LoadingIndicator(message: 'Recherche en cours...')
                : bookProvider.error != null
                    ? CustomErrorWidget(
                        message: bookProvider.error!,
                        onRetry: _searchBooks,
                      )
                    : bookProvider.discoveredBooks.isEmpty
                        ? _buildInitialState()
                        : ListView.builder(
                            padding: const EdgeInsets.all(8),
                            itemCount: bookProvider.discoveredBooks.length,
                            itemBuilder: (context, index) {
                              final book = bookProvider.discoveredBooks[index];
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
                                  // Pas d'action de favori dans l'écran de découverte
                                },
                              );
                            },
                          ),
          ),
        ],
      ),
      floatingActionButton: _searchController.text.isNotEmpty
          ? FloatingActionButton(
              onPressed: _searchBooks,
              child: const Icon(Icons.search),
            )
          : null,
    );
  }

  Widget _buildInitialState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Découvrez de nouveaux livres',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Recherchez par titre, auteur ou genre',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}