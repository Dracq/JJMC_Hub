import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../providers/auth_provider.dart';
import '../../../services/notification_service.dart';
import '../models/academics_models.dart';
import '../providers/academics_provider.dart';

class AcademicsScreen extends ConsumerStatefulWidget {
  const AcademicsScreen({super.key});

  @override
  ConsumerState<AcademicsScreen> createState() => _AcademicsScreenState();
}

class _AcademicsScreenState extends ConsumerState<AcademicsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  DateTime _screenOpenedAt = DateTime.now();
  int _activeTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    _tabController.addListener(() {
      if (_activeTabIndex != _tabController.index) {
        setState(() {
          _activeTabIndex = _tabController.index;
        });
      }
    });
    _screenOpenedAt = DateTime.now();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _listenForAnnouncements();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Academics'),
        bottom: TabBar(
          isScrollable: true,
          controller: _tabController,
          tabs: const [
            Tab(text: 'Notes Hub'),
            Tab(text: 'Timetable'),
            Tab(text: 'Attendance'),
            Tab(text: 'Exam Prep'),
            Tab(text: 'Syllabus'),
            Tab(text: 'Announcements'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _NotesHubTab(),
          _TimetableTab(),
          _AttendanceTab(),
          _ExamPrepTab(),
          _SyllabusTab(),
          _AnnouncementsTab(),
        ],
      ),
      floatingActionButton: AcademicsActionsFab(activeTabIndex: _activeTabIndex),
    );
  }

  void _listenForAnnouncements() {
    ref.listen<AsyncValue<List<Announcement>>>(announcementsStreamProvider,
        (previous, next) {
      next.whenData((items) {
        if (items.isEmpty) return;
        final latest = items.first;
        if (latest.createdAt != null && latest.createdAt!.isAfter(_screenOpenedAt)) {
          NotificationService.showNotification(
            title: 'Academic Announcement',
            body: latest.title,
          );
          _screenOpenedAt = DateTime.now();
        }
      });
    });
  }
}

class _NotesHubTab extends ConsumerWidget {
  const _NotesHubTab();

  static const List<String> _subjects = [
    'All',
    'Anatomy',
    'Physiology',
    'Biochemistry',
    'Pathology',
    'Pharmacology',
    'Medicine',
    'Surgery'
  ];
  static const List<String> _years = ['All', '1st', '2nd', '3rd', 'Final'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(notesStreamProvider);
    final selectedSubject = ref.watch(notesSubjectFilterProvider);
    final selectedYear = ref.watch(notesYearFilterProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: selectedSubject,
                  decoration: const InputDecoration(labelText: 'Subject'),
                  items: _subjects
                      .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      ref.read(notesSubjectFilterProvider.notifier).setFilter(value);
                    }
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: selectedYear,
                  decoration: const InputDecoration(labelText: 'Year'),
                  items:
                      _years.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      ref.read(notesYearFilterProvider.notifier).setFilter(value);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: notesAsync.when(
            data: (notes) {
              if (notes.isEmpty) {
                return const Center(child: Text('No notes found for this filter.'));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: notes.length,
                itemBuilder: (context, index) {
                  final note = notes[index];
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      title: Text(note.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text('${note.subject} | ${note.year} Year'),
                          Text('By ${note.uploadedByName}'),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 18),
                              const SizedBox(width: 4),
                              Text(note.averageRating.toStringAsFixed(1)),
                              const SizedBox(width: 4),
                              Text('(${note.ratingCount})'),
                            ],
                          ),
                        ],
                      ),
                      trailing: Wrap(
                        spacing: 4,
                        children: [
                          IconButton(
                            tooltip: 'Open PDF',
                            onPressed: () => launchUrl(Uri.parse(note.pdfUrl), mode: LaunchMode.externalApplication),
                            icon: const Icon(Icons.picture_as_pdf),
                          ),
                          IconButton(
                            tooltip: 'Rate',
                            onPressed: () => _showRateDialog(context, ref, note),
                            icon: const Icon(Icons.star_border),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text('Error loading notes: $error')),
          ),
        ),
      ],
    );
  }

  Future<void> _showRateDialog(BuildContext context, WidgetRef ref, NoteDocument note) async {
    final authUser = ref.read(authStateProvider).value;
    if (authUser == null) return;

    double current = 3;
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Rate Note'),
          content: StatefulBuilder(
            builder: (context, setLocalState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Slider(
                    value: current,
                    min: 1,
                    max: 5,
                    divisions: 4,
                    label: current.toStringAsFixed(0),
                    onChanged: (value) {
                      setLocalState(() {
                        current = value;
                      });
                    },
                  ),
                  Text('${current.toStringAsFixed(0)} / 5'),
                ],
              );
            },
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                await ref
                    .read(academicsServiceProvider)
                    .rateNote(noteId: note.id, userId: authUser.uid, rating: current);
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );
  }
}

class _TimetableTab extends ConsumerWidget {
  const _TimetableTab();

  static const List<String> _categories = ['All', 'Daily', 'Clinical'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref.watch(timetableCategoryProvider);
    final timetableAsync = ref.watch(filteredTimetableProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: _categories.map((item) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(item),
                  selected: item == category,
                  onSelected: (_) => ref.read(timetableCategoryProvider.notifier).setCategory(item),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: timetableAsync.when(
            data: (entries) {
              if (entries.isEmpty) {
                return const Center(child: Text('No timetable entries found.'));
              }
              final today = DateTime.now().weekday;
              return ListView.builder(
                itemCount: entries.length,
                itemBuilder: (context, index) {
                  final item = entries[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text(item.weekday.toString()),
                      ),
                      title: Text(item.title),
                      subtitle: Text(
                        '${item.subject} | ${item.startTime} - ${item.endTime}\n${item.location}',
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(item.category),
                          const SizedBox(height: 4),
                          if (item.reminderEnabled)
                            const Icon(Icons.notifications_active, size: 16, color: Colors.green),
                        ],
                      ),
                      selected: item.weekday == today,
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text('Error loading timetable: $error')),
          ),
        ),
      ],
    );
  }
}

class _AttendanceTab extends ConsumerWidget {
  const _AttendanceTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attendanceAsync = ref.watch(attendanceStreamProvider);

    return attendanceAsync.when(
      data: (records) {
        if (records.isEmpty) {
          return const Center(child: Text('No attendance records yet.'));
        }

        return ListView.builder(
          itemCount: records.length,
          itemBuilder: (context, index) {
            final item = records[index];
            final progress = (item.currentPercentage / 100).clamp(0.0, 1.0);
            final shortfall = item.requiredPercentage - item.currentPercentage;
            final isSafe = shortfall <= 0;
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.subject, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(
                      'Current: ${item.currentPercentage.toStringAsFixed(1)}% | Required: ${item.requiredPercentage.toStringAsFixed(1)}%',
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 10,
                      color: isSafe ? Colors.green : Colors.orange,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isSafe
                          ? 'On track'
                          : 'Need ${shortfall.toStringAsFixed(1)}% more to reach requirement',
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Error: $error')),
    );
  }
}

class _ExamPrepTab extends ConsumerStatefulWidget {
  const _ExamPrepTab();

  @override
  ConsumerState<_ExamPrepTab> createState() => _ExamPrepTabState();
}

class _ExamPrepTabState extends ConsumerState<_ExamPrepTab> {
  int _flashcardIndex = 0;
  bool _showAnswer = false;

  @override
  Widget build(BuildContext context) {
    final questionsAsync = ref.watch(examQuestionsStreamProvider);
    final topicsAsync = ref.watch(importantTopicsStreamProvider);
    final flashcardsAsync = ref.watch(flashcardsStreamProvider);

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Text('Previous Year Questions', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        questionsAsync.when(
          data: (questions) {
            if (questions.isEmpty) {
              return const Card(child: ListTile(title: Text('No previous year questions yet.')));
            }
            return Column(
              children: questions.map((q) {
                return Card(
                  child: ListTile(
                    title: Text(q.title),
                    subtitle: Text('${q.subject} | ${q.year}\n${q.description}'),
                    trailing: q.fileUrl == null
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.open_in_new),
                            onPressed: () => launchUrl(Uri.parse(q.fileUrl!),
                                mode: LaunchMode.externalApplication),
                          ),
                  ),
                );
              }).toList(),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Text('Error loading questions: $error'),
        ),
        const SizedBox(height: 16),
        Text('Important Topics', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        topicsAsync.when(
          data: (topics) {
            if (topics.isEmpty) {
              return const Card(child: ListTile(title: Text('No important topics added.')));
            }
            return Column(
              children: topics
                  .map((topic) => Card(
                        child: ListTile(
                          title: Text(topic.topic),
                          subtitle: Text('${topic.subject}\n${topic.note}'),
                        ),
                      ))
                  .toList(),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Text('Error loading topics: $error'),
        ),
        const SizedBox(height: 16),
        Text('Flashcards', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        flashcardsAsync.when(
          data: (cards) {
            if (cards.isEmpty) {
              return const Card(child: ListTile(title: Text('No flashcards yet.')));
            }
            final card = cards[_flashcardIndex % cards.length];
            return Column(
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _showAnswer = !_showAnswer;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 170),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(card.subject, style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        Text(
                          _showAnswer ? card.answer : card.question,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const Spacer(),
                        Text(_showAnswer ? 'Tap to show question' : 'Tap to reveal answer'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _showAnswer = false;
                            _flashcardIndex = (_flashcardIndex - 1 + cards.length) % cards.length;
                          });
                        },
                        child: const Text('Prev'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _showAnswer = false;
                            _flashcardIndex = (_flashcardIndex + 1) % cards.length;
                          });
                        },
                        child: const Text('Next'),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Text('Error loading flashcards: $error'),
        ),
      ],
    );
  }
}

class _SyllabusTab extends ConsumerWidget {
  const _SyllabusTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syllabusAsync = ref.watch(syllabusStreamProvider);

    return syllabusAsync.when(
      data: (items) {
        if (items.isEmpty) {
          return const Center(child: Text('No syllabus topics added.'));
        }

        final completed = items.where((item) => item.isCompleted).length;
        final progress = items.isEmpty ? 0.0 : completed / items.length;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Progress: $completed / ${items.length}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(value: progress, minHeight: 10),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final topic = items[index];
                  return CheckboxListTile(
                    value: topic.isCompleted,
                    title: Text(topic.topic),
                    subtitle: Text(topic.subject),
                    onChanged: (value) async {
                      if (value == null) return;
                      await ref
                          .read(academicsServiceProvider)
                          .markSyllabusComplete(id: topic.id, isCompleted: value);
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Error loading syllabus: $error')),
    );
  }
}

class _AnnouncementsTab extends ConsumerWidget {
  const _AnnouncementsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final announcementsAsync = ref.watch(announcementsStreamProvider);
    final isAdminAsync = ref.watch(isAcademicsAdminProvider);

    return Column(
      children: [
        Expanded(
          child: announcementsAsync.when(
            data: (announcements) {
              if (announcements.isEmpty) {
                return const Center(child: Text('No announcements posted.'));
              }
              return ListView.builder(
                itemCount: announcements.length,
                itemBuilder: (context, index) {
                  final item = announcements[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      title: Text(item.title),
                      subtitle: Text(item.body),
                      trailing: Text(item.postedBy),
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text('Error loading announcements: $error')),
          ),
        ),
        isAdminAsync.when(
          data: (isAdmin) {
            if (!isAdmin) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showPostAnnouncementDialog(context, ref),
                  icon: const Icon(Icons.campaign),
                  label: const Text('Post Announcement'),
                ),
              ),
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}

Future<void> _showPostAnnouncementDialog(BuildContext context, WidgetRef ref) async {
  final titleController = TextEditingController();
  final bodyController = TextEditingController();
  final user = ref.read(currentUserProvider).value;
  if (user == null) return;

  await showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Post Announcement'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title')),
            TextField(
              controller: bodyController,
              decoration: const InputDecoration(labelText: 'Body'),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.trim().isEmpty || bodyController.text.trim().isEmpty) {
                return;
              }
              await ref.read(academicsServiceProvider).postAnnouncement(
                    title: titleController.text.trim(),
                    body: bodyController.text.trim(),
                    postedBy: user.name,
                  );
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Post'),
          ),
        ],
      );
    },
  );
}

class AcademicsActionsFab extends ConsumerWidget {
  const AcademicsActionsFab({super.key, required this.activeTabIndex});

  final int activeTabIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    switch (activeTabIndex) {
      case 0:
        return FloatingActionButton.extended(
          onPressed: () => _showUploadNoteDialog(context, ref),
          icon: const Icon(Icons.upload_file),
          label: const Text('Upload Note'),
        );
      case 1:
        return FloatingActionButton.extended(
          onPressed: () => _showAddTimetableDialog(context, ref),
          icon: const Icon(Icons.add_alarm),
          label: const Text('Add Slot'),
        );
      case 2:
        return FloatingActionButton.extended(
          onPressed: () => _showAddAttendanceDialog(context, ref),
          icon: const Icon(Icons.add_chart),
          label: const Text('Add Attendance'),
        );
      case 3:
        return FloatingActionButton.extended(
          onPressed: () => _showExamPrepActions(context, ref),
          icon: const Icon(Icons.add),
          label: const Text('Add Prep Item'),
        );
      case 4:
        return FloatingActionButton.extended(
          onPressed: () => _showAddSyllabusDialog(context, ref),
          icon: const Icon(Icons.checklist),
          label: const Text('Add Topic'),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

Future<void> _showUploadNoteDialog(BuildContext context, WidgetRef ref) async {
  final titleController = TextEditingController();
  final subjectController = TextEditingController();
  final yearController = TextEditingController();
  final user = ref.read(currentUserProvider).value;
  if (user == null) return;

  File? selectedFile;

  await showDialog<void>(
    context: context,
    builder: (context) {
      return StatefulBuilder(builder: (context, setLocalState) {
        return AlertDialog(
          title: const Text('Upload Note PDF'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title')),
                TextField(
                    controller: subjectController, decoration: const InputDecoration(labelText: 'Subject')),
                TextField(controller: yearController, decoration: const InputDecoration(labelText: 'Year')),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        selectedFile == null ? 'No PDF selected' : selectedFile!.path.split('\\').last,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        final result = await FilePicker.platform.pickFiles(
                          type: FileType.custom,
                          allowedExtensions: ['pdf'],
                        );
                        if (result != null && result.files.single.path != null) {
                          setLocalState(() {
                            selectedFile = File(result.files.single.path!);
                          });
                        }
                      },
                      child: const Text('Pick PDF'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.trim().isEmpty ||
                    subjectController.text.trim().isEmpty ||
                    yearController.text.trim().isEmpty ||
                    selectedFile == null) {
                  return;
                }
                await ref.read(academicsServiceProvider).uploadNote(
                      title: titleController.text.trim(),
                      subject: subjectController.text.trim(),
                      year: yearController.text.trim(),
                      uploadedBy: user.uid,
                      uploadedByName: user.name,
                      pdfFile: selectedFile!,
                    );
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Upload'),
            ),
          ],
        );
      });
    },
  );
}

Future<void> _showAddTimetableDialog(BuildContext context, WidgetRef ref) async {
  final titleController = TextEditingController();
  final subjectController = TextEditingController();
  final startController = TextEditingController(text: '09:00');
  final endController = TextEditingController(text: '10:00');
  final locationController = TextEditingController();
  final user = ref.read(authStateProvider).value;
  if (user == null) return;

  int weekday = DateTime.now().weekday;
  String category = 'Daily';
  bool reminderEnabled = true;
  int reminderMinutesBefore = 15;

  await showDialog<void>(
    context: context,
    builder: (context) {
      return StatefulBuilder(builder: (context, setLocalState) {
        return AlertDialog(
          title: const Text('Add Timetable Slot'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title')),
                TextField(
                    controller: subjectController, decoration: const InputDecoration(labelText: 'Subject')),
                DropdownButtonFormField<String>(
                  value: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: const [
                    DropdownMenuItem(value: 'Daily', child: Text('Daily')),
                    DropdownMenuItem(value: 'Clinical', child: Text('Clinical')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setLocalState(() => category = value);
                    }
                  },
                ),
                DropdownButtonFormField<int>(
                  value: weekday,
                  decoration: const InputDecoration(labelText: 'Weekday'),
                  items: const [
                    DropdownMenuItem(value: 1, child: Text('Mon')),
                    DropdownMenuItem(value: 2, child: Text('Tue')),
                    DropdownMenuItem(value: 3, child: Text('Wed')),
                    DropdownMenuItem(value: 4, child: Text('Thu')),
                    DropdownMenuItem(value: 5, child: Text('Fri')),
                    DropdownMenuItem(value: 6, child: Text('Sat')),
                    DropdownMenuItem(value: 7, child: Text('Sun')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setLocalState(() => weekday = value);
                    }
                  },
                ),
                TextField(
                    controller: startController,
                    decoration: const InputDecoration(labelText: 'Start Time (HH:mm)')),
                TextField(
                    controller: endController,
                    decoration: const InputDecoration(labelText: 'End Time (HH:mm)')),
                TextField(
                    controller: locationController,
                    decoration: const InputDecoration(labelText: 'Location')),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Enable reminder'),
                  value: reminderEnabled,
                  onChanged: (value) => setLocalState(() => reminderEnabled = value),
                ),
                if (reminderEnabled)
                  TextField(
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Reminder mins before'),
                    controller: TextEditingController(text: reminderMinutesBefore.toString()),
                    onChanged: (value) {
                      reminderMinutesBefore = int.tryParse(value) ?? 15;
                    },
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.trim().isEmpty || subjectController.text.trim().isEmpty) {
                  return;
                }
                final item = TimetableEntry(
                  id: '',
                  title: titleController.text.trim(),
                  category: category,
                  subject: subjectController.text.trim(),
                  weekday: weekday,
                  startTime: startController.text.trim(),
                  endTime: endController.text.trim(),
                  location: locationController.text.trim(),
                  reminderEnabled: reminderEnabled,
                  reminderMinutesBefore: reminderMinutesBefore,
                  ownerId: user.uid,
                );
                await ref.read(academicsServiceProvider).upsertTimetableEntry(item);

                if (reminderEnabled) {
                  await NotificationService.showNotification(
                    title: 'Reminder added',
                    body: '${item.title} scheduled on weekday ${item.weekday}',
                  );
                }

                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      });
    },
  );
}

Future<void> _showAddAttendanceDialog(BuildContext context, WidgetRef ref) async {
  final subjectController = TextEditingController();
  final attendedController = TextEditingController();
  final totalController = TextEditingController();
  final requiredController = TextEditingController(text: '75');
  final user = ref.read(authStateProvider).value;
  if (user == null) return;

  await showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Add Attendance Record'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: subjectController, decoration: const InputDecoration(labelText: 'Subject')),
              TextField(
                controller: attendedController,
                decoration: const InputDecoration(labelText: 'Attended Classes'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: totalController,
                decoration: const InputDecoration(labelText: 'Total Classes'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: requiredController,
                decoration: const InputDecoration(labelText: 'Required %'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final attended = int.tryParse(attendedController.text.trim()) ?? 0;
              final total = int.tryParse(totalController.text.trim()) ?? 0;
              final required = double.tryParse(requiredController.text.trim()) ?? 75;
              if (subjectController.text.trim().isEmpty || total < attended) {
                return;
              }

              final record = AttendanceRecord(
                id: '',
                subject: subjectController.text.trim(),
                attendedClasses: attended,
                totalClasses: total,
                requiredPercentage: required,
                ownerId: user.uid,
              );

              await ref.read(academicsServiceProvider).upsertAttendance(record);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      );
    },
  );
}

Future<void> _showExamPrepActions(BuildContext context, WidgetRef ref) async {
  await showModalBottomSheet<void>(
    context: context,
    builder: (context) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.description),
              title: const Text('Add Previous Year Question'),
              onTap: () async {
                Navigator.pop(context);
                await _showAddQuestionDialog(context, ref);
              },
            ),
            ListTile(
              leading: const Icon(Icons.lightbulb),
              title: const Text('Add Important Topic'),
              onTap: () async {
                Navigator.pop(context);
                await _showAddImportantTopicDialog(context, ref);
              },
            ),
            ListTile(
              leading: const Icon(Icons.style),
              title: const Text('Add Flashcard'),
              onTap: () async {
                Navigator.pop(context);
                await _showAddFlashcardDialog(context, ref);
              },
            ),
          ],
        ),
      );
    },
  );
}

Future<void> _showAddQuestionDialog(BuildContext context, WidgetRef ref) async {
  final subjectController = TextEditingController();
  final yearController = TextEditingController();
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final user = ref.read(authStateProvider).value;
  if (user == null) return;

  File? selectedFile;

  await showDialog<void>(
    context: context,
    builder: (context) {
      return StatefulBuilder(builder: (context, setLocalState) {
        return AlertDialog(
          title: const Text('Add Previous Year Question'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: subjectController, decoration: const InputDecoration(labelText: 'Subject')),
                TextField(controller: yearController, decoration: const InputDecoration(labelText: 'Year')),
                TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title')),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        selectedFile == null ? 'No attachment' : selectedFile!.path.split('\\').last,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        final result = await FilePicker.platform.pickFiles();
                        if (result != null && result.files.single.path != null) {
                          setLocalState(() {
                            selectedFile = File(result.files.single.path!);
                          });
                        }
                      },
                      child: const Text('Attach'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (subjectController.text.trim().isEmpty || titleController.text.trim().isEmpty) {
                  return;
                }

                final question = ExamQuestion(
                  id: '',
                  subject: subjectController.text.trim(),
                  year: yearController.text.trim(),
                  title: titleController.text.trim(),
                  description: descriptionController.text.trim(),
                  fileUrl: null,
                  ownerId: user.uid,
                );

                await ref.read(academicsServiceProvider).addExamQuestion(question, attachment: selectedFile);
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      });
    },
  );
}

Future<void> _showAddImportantTopicDialog(BuildContext context, WidgetRef ref) async {
  final subjectController = TextEditingController();
  final topicController = TextEditingController();
  final noteController = TextEditingController();
  final user = ref.read(authStateProvider).value;
  if (user == null) return;

  await showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Add Important Topic'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: subjectController, decoration: const InputDecoration(labelText: 'Subject')),
              TextField(controller: topicController, decoration: const InputDecoration(labelText: 'Topic')),
              TextField(controller: noteController, decoration: const InputDecoration(labelText: 'Note')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (subjectController.text.trim().isEmpty || topicController.text.trim().isEmpty) {
                return;
              }
              await ref.read(academicsServiceProvider).addImportantTopic(
                    ImportantTopic(
                      id: '',
                      subject: subjectController.text.trim(),
                      topic: topicController.text.trim(),
                      note: noteController.text.trim(),
                      ownerId: user.uid,
                    ),
                  );
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      );
    },
  );
}

Future<void> _showAddFlashcardDialog(BuildContext context, WidgetRef ref) async {
  final subjectController = TextEditingController();
  final questionController = TextEditingController();
  final answerController = TextEditingController();
  final user = ref.read(authStateProvider).value;
  if (user == null) return;

  await showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Add Flashcard'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: subjectController, decoration: const InputDecoration(labelText: 'Subject')),
              TextField(
                controller: questionController,
                decoration: const InputDecoration(labelText: 'Question'),
                maxLines: 2,
              ),
              TextField(
                controller: answerController,
                decoration: const InputDecoration(labelText: 'Answer'),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (subjectController.text.trim().isEmpty ||
                  questionController.text.trim().isEmpty ||
                  answerController.text.trim().isEmpty) {
                return;
              }
              await ref.read(academicsServiceProvider).addFlashcard(
                    FlashcardItem(
                      id: '',
                      subject: subjectController.text.trim(),
                      question: questionController.text.trim(),
                      answer: answerController.text.trim(),
                      ownerId: user.uid,
                    ),
                  );
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      );
    },
  );
}

Future<void> _showAddSyllabusDialog(BuildContext context, WidgetRef ref) async {
  final subjectController = TextEditingController();
  final topicController = TextEditingController();
  final user = ref.read(authStateProvider).value;
  if (user == null) return;

  await showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Add Syllabus Topic'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: subjectController, decoration: const InputDecoration(labelText: 'Subject')),
            TextField(controller: topicController, decoration: const InputDecoration(labelText: 'Topic')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (subjectController.text.trim().isEmpty || topicController.text.trim().isEmpty) {
                return;
              }
              await ref.read(academicsServiceProvider).addSyllabusTopic(
                    SyllabusTopic(
                      id: '',
                      subject: subjectController.text.trim(),
                      topic: topicController.text.trim(),
                      isCompleted: false,
                      ownerId: user.uid,
                    ),
                  );
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      );
    },
  );
}
