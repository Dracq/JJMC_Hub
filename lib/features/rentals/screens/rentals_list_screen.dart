import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_ui_firestore/firebase_ui_firestore.dart';
import 'package:shimmer/shimmer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/rental_model.dart';
// import '../providers/rentals_provider.dart'; // Unused in list screen since it uses FirestoreListView directly
import 'add_edit_rental_screen.dart';
import '../../../providers/auth_provider.dart';

class RentalsListScreen extends ConsumerWidget {
  const RentalsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    Query query = FirebaseFirestore.instance.collection('rentals').orderBy('createdAt', descending: true);
    
    return Scaffold(
      appBar: AppBar(title: const Text('Room & House Rentals')),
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
            emptyBuilder: (context) => const Center(child: Text('No rentals found.')),
            errorBuilder: (context, error, stackTrace) => Center(child: Text('Error: $error')),
            itemBuilder: (context, doc) {
              final item = RentalItem.fromMap(doc.data(), doc.id);
              final isOwner = item.ownerId == user.uid;
              final isSaved = user.savedPostIds.contains(item.id);

              return Card(
                margin: const EdgeInsets.all(12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (item.imageUrls.isNotEmpty)
                      SizedBox(
                        height: 220,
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
                                    '₹${item.rent.toStringAsFixed(0)}/mo',
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueAccent),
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
                                      onPressed: () => FirebaseFirestore.instance.collection('rentals').doc(item.id).delete(),
                                    ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.location_on, size: 16, color: Colors.grey),
                              const SizedBox(width: 4),
                              Expanded(child: Text(item.location, style: TextStyle(color: Colors.grey[700]))),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text('Amenities: ${item.amenities}', maxLines: 2, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 4),
                          Text('Roommates: ${item.roommatePreference}', style: const TextStyle(fontStyle: FontStyle.italic)),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Contact Landlord'),
                                    content: Text('Owner ID: ${item.ownerId}\n\nChat functionality coming soon!'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))
                                    ],
                                  )
                                );
                              },
                              icon: const Icon(Icons.real_estate_agent),
                              label: const Text('Contact Owner'),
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
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEditRentalScreen())),
        child: const Icon(Icons.add_home),
      ),
    );
  }
}
