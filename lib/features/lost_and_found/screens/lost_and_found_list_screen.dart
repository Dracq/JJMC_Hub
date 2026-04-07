import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_ui_firestore/firebase_ui_firestore.dart';
import 'package:shimmer/shimmer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/lost_item_model.dart';
import '../providers/lost_and_found_provider.dart';
import 'add_edit_lost_item_screen.dart';
import '../../../providers/auth_provider.dart';

class LostAndFoundListScreen extends ConsumerWidget {
  const LostAndFoundListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final typeFilter = ref.watch(lostAndFoundFilterProvider);
    final userAsync = ref.watch(currentUserProvider);

    Query query = FirebaseFirestore.instance.collection('lost_and_found').orderBy('createdAt', descending: true);
    if (typeFilter != 'All') {
      query = query.where('type', isEqualTo: typeFilter);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lost & Found'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: ['All', 'Lost', 'Found'].map((type) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0, bottom: 8.0),
                  child: ChoiceChip(
                    label: Text(type),
                    selected: typeFilter == type,
                    onSelected: (selected) {
                      if (selected) ref.read(lostAndFoundFilterProvider.notifier).updateFilter(type);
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
            emptyBuilder: (context) => const Center(child: Text('No reports found.')),
            errorBuilder: (context, error, stackTrace) => Center(child: Text('Error: $error')),
            itemBuilder: (context, doc) {
              final item = LostItem.fromMap(doc.data(), doc.id);
              final isOwner = item.ownerId == user.uid;
              final isSaved = user.savedPostIds.contains(item.id);

              return Card(
                margin: const EdgeInsets.all(12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (item.imageUrl != null)
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                        child: CachedNetworkImage(
                          imageUrl: item.imageUrl!, 
                          height: 200, 
                          fit: BoxFit.cover, 
                          errorWidget: (_, __, ___) => const Icon(Icons.error),
                          placeholder: (_, __) => Container(height: 200, color: Colors.grey[200]),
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
                                child: Text(item.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold), maxLines: 1),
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
                                      onPressed: () => FirebaseFirestore.instance.collection('lost_and_found').doc(item.id).delete(),
                                    ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Chip(
                                label: Text(item.type, style: const TextStyle(color: Colors.white)),
                                backgroundColor: item.type == 'Lost' ? Colors.redAccent : Colors.green,
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(item.location, style: TextStyle(color: Colors.grey[600]))),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(item.description, maxLines: 3, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () => showDialog(context: context, builder: (c) => AlertDialog(title: const Text('Contact Details'), content: Text('Owner ID: ${item.ownerId}'))),
                              icon: const Icon(Icons.contact_mail),
                              label: const Text('Contact Internally'),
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
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEditLostItemScreen())),
        child: const Icon(Icons.add_a_photo),
      ),
    );
  }
}
