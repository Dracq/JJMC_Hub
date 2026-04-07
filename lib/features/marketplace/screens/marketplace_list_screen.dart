import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_ui_firestore/firebase_ui_firestore.dart';
import 'package:shimmer/shimmer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/marketplace_model.dart';
import '../providers/marketplace_provider.dart';
import 'add_edit_marketplace_screen.dart';
import '../../../providers/auth_provider.dart';

class MarketplaceListScreen extends ConsumerWidget {
  const MarketplaceListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoryFilter = ref.watch(mplaceCategoryProvider);
    final userAsync = ref.watch(currentUserProvider);

    Query query = FirebaseFirestore.instance.collection('marketplace').orderBy('createdAt', descending: true);
    if (categoryFilter != 'All') {
      query = query.where('category', isEqualTo: categoryFilter);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Marketplace'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: ['All', 'Vehicles', 'Electronics', 'Others'].map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0, bottom: 8.0),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: categoryFilter == cat,
                    onSelected: (selected) {
                      if (selected) ref.read(mplaceCategoryProvider.notifier).updateFilter(cat);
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
                    child: Container(height: 350, width: double.infinity, color: Colors.white),
                  ),
                );
              },
            ),
            emptyBuilder: (context) => const Center(child: Text('No products found.')),
            errorBuilder: (context, error, stackTrace) => Center(child: Text('Error: $error')),
            itemBuilder: (context, doc) {
              final item = MarketplaceItem.fromMap(doc.data(), doc.id);
              final isOwner = item.ownerId == user.uid;
              final isSaved = user.savedPostIds.contains(item.id);

              return Card(
                margin: const EdgeInsets.all(12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (item.imageUrls.isNotEmpty)
                      SizedBox(
                        height: 250,
                        child: PageView.builder(
                          itemCount: item.imageUrls.length,
                          itemBuilder: (context, imgIndex) {
                            return ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                              child: CachedNetworkImage(
                                imageUrl: item.imageUrls[imgIndex],
                                fit: BoxFit.cover,
                                errorWidget: (_, __, ___) => const Center(child: Icon(Icons.error)),
                                placeholder: (_, __) => Container(color: Colors.grey[200]),
                              ),
                            );
                          },
                        ),
                      ),
                    Padding(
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
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    '₹${item.price.toStringAsFixed(0)}',
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                                  ),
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
                                      onPressed: () => FirebaseFirestore.instance.collection('marketplace').doc(item.id).delete(),
                                    ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('${item.category} • ${item.type} • ${item.condition}', style: TextStyle(color: Colors.grey[700])),
                          const SizedBox(height: 12),
                          Text(item.description, maxLines: 3, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Contact Seller'),
                                    content: Text('Owner ID: ${item.ownerId}\n\nChat functionality coming soon!'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))
                                    ],
                                  )
                                );
                              },
                              icon: const Icon(Icons.chat),
                              label: const Text('Contact Seller'),
                            ),
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, stack) => Center(child: Text('Error loading user: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEditMarketplaceScreen())),
        child: const Icon(Icons.add_business),
      ),
    );
  }
}
