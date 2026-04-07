import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/emergency_provider.dart';
import '../../../../widgets/custom_item_card.dart';
import 'add_edit_emergency_screen.dart';

class EmergencyListScreen extends ConsumerWidget {
  const EmergencyListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final emergencyAsyncValue = ref.watch(emergencyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Contacts'),
        backgroundColor: Colors.red[800],
        foregroundColor: Colors.white,
      ),
      body: emergencyAsyncValue.when(
        data: (contacts) {
          if (contacts.isEmpty) {
            return const Center(child: Text('No emergency contacts available.'));
          }
          return ListView.builder(
            itemCount: contacts.length,
            itemBuilder: (context, index) {
              final contact = contacts[index];
              return CustomItemCard(
                title: contact.name,
                subtitle: 'Role: ${contact.role}',
                trailingText: 'Call',
                onTap: () {
                  // Simulate phone call action
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Calling ${contact.phone}...')),
                  );
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('Error: $error')),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.red[800],
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditEmergencyScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
