import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/events_provider.dart';
import 'add_edit_event_screen.dart';

class EventsListScreen extends ConsumerWidget {
  const EventsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventType = ref.watch(eventTypeFilterProvider);
    final eventsAsync = ref.watch(filteredEventsByTypeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Event Announcements')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Text('Cultural Announcements'),
                    selected: eventType == 'Cultural',
                    onSelected: (selected) {
                      if (selected) {
                        ref.read(eventTypeFilterProvider.notifier).setEventType('Cultural');
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ChoiceChip(
                    label: const Text('Sports Announcements'),
                    selected: eventType == 'Sports',
                    onSelected: (selected) {
                      if (selected) {
                        ref.read(eventTypeFilterProvider.notifier).setEventType('Sports');
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: eventsAsync.when(
              data: (events) {
                if (events.isEmpty) {
                  return Center(
                    child: Text(
                      eventType == 'Cultural'
                          ? 'No cultural announcements yet.'
                          : 'No sports announcements yet.',
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: events.length,
                  itemBuilder: (context, index) {
                    final event = events[index];
                    final eventIcon = event.eventType == 'Sports'
                        ? Icons.sports_soccer
                        : Icons.celebration;
                    final eventColor = event.eventType == 'Sports'
                        ? Colors.blue
                        : Colors.deepOrange;

                    final dateText =
                        '${event.date.day}/${event.date.month}/${event.date.year} ${event.date.hour}:${event.date.minute.toString().padLeft(2, '0')}';

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: CircleAvatar(
                          backgroundColor: eventColor.withValues(alpha: 0.2),
                          child: Icon(eventIcon, color: eventColor),
                        ),
                        title: Text(
                          event.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'When: $dateText\nWhere: ${event.location}\n\n${event.description}',
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error loading announcements: $e')),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditEventScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
