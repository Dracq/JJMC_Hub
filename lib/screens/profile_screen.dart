import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  
  String _name = '';
  String _course = '';
  String _year = '';

  bool _isEditing = false;
  bool _isLoading = false;

  void _saveProfile(UserModel currentUser) async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() => _isLoading = true);

      try {
        final updatedUser = currentUser.copyWith(
          name: _name.isNotEmpty ? _name : currentUser.name,
          course: _course.isNotEmpty ? _course : currentUser.course,
          year: _year.isNotEmpty ? _year : currentUser.year,
        );

        await ref.read(databaseServiceProvider).updateProfile(updatedUser);
        
        if (mounted) {
          setState(() {
            _isEditing = false;
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile Updated Successfully')));
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.close : Icons.edit),
            onPressed: () => setState(() => _isEditing = !_isEditing),
          )
        ],
      ),
      body: userAsync.when(
        data: (user) {
          if (user == null) return const Center(child: Text('User details not found.'));
          return _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          child: Text(
                            user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                            style: const TextStyle(fontSize: 40, color: Colors.white),
                          ),
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          initialValue: user.name,
                          enabled: _isEditing,
                          decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder()),
                          onSaved: (v) => _name = v ?? '',
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          initialValue: user.email,
                          enabled: false,
                          decoration: const InputDecoration(labelText: 'Email Address', border: OutlineInputBorder()),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          initialValue: user.studentId,
                          enabled: false,
                          decoration: const InputDecoration(labelText: 'Student ID', border: OutlineInputBorder()),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          initialValue: user.course,
                          enabled: _isEditing,
                          decoration: const InputDecoration(labelText: 'Course', border: OutlineInputBorder()),
                          onSaved: (v) => _course = v ?? '',
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          initialValue: user.year,
                          enabled: _isEditing,
                          decoration: const InputDecoration(labelText: 'Year of Study (e.g. 1st, 2nd)', border: OutlineInputBorder()),
                          onSaved: (v) => _year = v ?? '',
                        ),
                        const SizedBox(height: 32),
                        if (_isEditing)
                          ElevatedButton(
                            onPressed: () => _saveProfile(user),
                            child: const Padding(
                              padding: EdgeInsets.all(12.0),
                              child: Text('Save Changes', style: TextStyle(fontSize: 18)),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, stack) => Center(child: Text('Error loading profile: $e')),
      ),
    );
  }
}
