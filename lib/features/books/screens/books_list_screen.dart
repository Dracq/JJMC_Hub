import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_ui_firestore/firebase_ui_firestore.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/book_model.dart';
import '../providers/books_provider.dart';
import 'add_edit_book_screen.dart';
import '../../../providers/auth_provider.dart';

class BooksListScreen extends ConsumerWidget {
  const BooksListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchParam = ref.watch(booksSearchQueryProvider).toLowerCase();
    final typeFilter = ref.watch(booksFilterProvider);
    final userAsync = ref.watch(currentUserProvider);

    Query query = FirebaseFirestore.instance.collection('books').orderBy('createdAt', descending: true);
    if (typeFilter != 'All') {
      query = query.where('type', isEqualTo: typeFilter);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Books Library'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: ['All', 'Sell', 'Rent', 'Free'].map((type) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0, bottom: 8.0),
                  child: ChoiceChip(
                    label: Text(type),
                    selected: typeFilter == type,
                    onSelected: (selected) {
                      if (selected) ref.read(booksFilterProvider.notifier).updateFilter(type);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
      body: userAsync.when(
        data: (user) {
          if (user == null) return const Center(child: Text('User not found.'));
          final isAdmin = user.email == 'admin@college.edu';
          
          return FirestoreListView<Map<String, dynamic>>(
            query: query as Query<Map<String, dynamic>>,
            pageSize: 10,
            loadingBuilder: (context) => ListView.builder(
              itemCount: 5,
              itemBuilder: (context, index) {
                return Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: Card(
                    margin: const EdgeInsets.all(12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Container(height: 250, width: double.infinity, color: Colors.white),
                  ),
                );
              },
            ),
            emptyBuilder: (context) => const Center(child: Text('No books found.')),
            errorBuilder: (context, error, stackTrace) => Center(child: Text('Error: $error')),
            itemBuilder: (context, doc) {
              final item = Book.fromMap(doc.data(), doc.id);
              final isOwner = item.ownerId == user.uid;
              final isSaved = user.savedPostIds.contains(item.id);

              if (searchParam.isNotEmpty && 
                  !item.title.toLowerCase().contains(searchParam) && 
                  !item.subject.toLowerCase().contains(searchParam)) {
                return const SizedBox.shrink();
              }

              return Opacity(
                opacity: item.isSold ? 0.6 : 1.0,
                child: Card(
                  margin: const EdgeInsets.all(12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  decoration: item.isSold ? TextDecoration.lineThrough : null,
                                ),
                                maxLines: 1,
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border, color: isSaved ? Colors.blue : Colors.grey),
                                  onPressed: () async {
                                    await ref.read(databaseServiceProvider).toggleSavedPost(user.uid, item.id, !isSaved);
                                    ref.invalidate(currentUserProvider);
                                  },
                                ),
                                if (isOwner || isAdmin)
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => FirebaseFirestore.instance.collection('books').doc(item.id).delete(),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('Author: ${item.author} | Subject: ${item.subject}'),
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Chip(
                              label: Text(item.type, style: const TextStyle(color: Colors.white)),
                              backgroundColor: item.type == 'Free' ? Colors.green : Colors.orange,
                            ),
                            const Spacer(),
                            if (item.price > 0)
                              Text('₹${item.price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(item.description, maxLines: 3, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            if (item.pdfUrl != null && !item.isSold)
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => launchUrl(Uri.parse(item.pdfUrl!), mode: LaunchMode.externalApplication),
                                  icon: const Icon(Icons.picture_as_pdf),
                                  label: const Text('Read PDF'),
                                ),
                              ),
                            if (isOwner && !item.isSold) ...[
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => FirebaseFirestore.instance.collection('books').doc(item.id).update({'isSold': true}),
                                  icon: const Icon(Icons.check),
                                  label: const Text('Mark Sold'),
                                ),
                              ),
                            ] else if (!item.isSold && item.pdfUrl == null) ...[
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => showDialog(context: context, builder: (c) => AlertDialog(content: Text('Contact Owner: ${item.ownerId}'))),
                                  icon: const Icon(Icons.chat),
                                  label: const Text('Message'),
                                ),
                              ),
                            ]
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, stack) => Center(child: Text('Error loading user: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEditBookScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}
