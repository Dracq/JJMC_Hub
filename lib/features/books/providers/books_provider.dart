import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/book_model.dart';
import '../services/books_service.dart';

final booksServiceProvider = Provider<BooksService>((ref) {
  return BooksService();
});

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void updateQuery(String q) => state = q;
}

class FilterNotifier extends Notifier<String> {
  @override
  String build() => 'All';
  void updateFilter(String f) => state = f;
}

final booksSearchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);
final booksFilterProvider = NotifierProvider<FilterNotifier, String>(FilterNotifier.new);

final booksStreamProvider = StreamProvider<List<Book>>((ref) {
  final service = ref.watch(booksServiceProvider);
  return service.getBooksStream();
});

// A provider that acts as the filtered source of truth
final filteredBooksProvider = Provider<AsyncValue<List<Book>>>((ref) {
  final backendStream = ref.watch(booksStreamProvider);
  final searchQuery = ref.watch(booksSearchQueryProvider).toLowerCase();
  final filterType = ref.watch(booksFilterProvider);

  return backendStream.whenData((books) {
    return books.where((book) {
      // 1. Filter by Search Query
      final matchesSearch = book.title.toLowerCase().contains(searchQuery) ||
                            book.author.toLowerCase().contains(searchQuery) ||
                            book.subject.toLowerCase().contains(searchQuery);
                            
      // 2. Filter by Type
      final matchesFilter = filterType == 'All' || book.type == filterType;

      return matchesSearch && matchesFilter;
    }).toList();
  });
});
