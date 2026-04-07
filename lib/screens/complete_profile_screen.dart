import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_snackbar.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/primary_button.dart';

class CompleteProfileScreen extends ConsumerStatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  ConsumerState<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends ConsumerState<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _studentIdController = TextEditingController();
  final _phoneController = TextEditingController();

  final List<String> _yearOptions = const [
    '1st Year',
    '2nd Year',
    '3rd Year',
    '4th Year',
    'Internship',
  ];

  String? _selectedYear;
  final String _course = 'MBBS';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    _nameController.text = user?.displayName ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _studentIdController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String? _validatePhone(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Phone number is required';
    final phoneRegex = RegExp(r'^\+?[0-9]{10,15}$');
    if (!phoneRegex.hasMatch(v)) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final authUser = FirebaseAuth.instance.currentUser;
    if (authUser == null) {
      if (mounted) {
        CustomSnackBar.showError(context, 'Session expired. Please login again.');
      }
      return;
    }

    setState(() => _isSaving = true);

    try {
      final userModel = UserModel(
        uid: authUser.uid,
        name: _nameController.text.trim(),
        email: (authUser.email ?? '').trim(),
        studentId: _studentIdController.text.trim(),
        year: _selectedYear!.trim(),
        course: _course,
        phoneNumber: _phoneController.text.trim(),
      );

      await ref.read(databaseServiceProvider).saveUser(userModel);
      ref.invalidate(currentUserProvider);
      if (mounted) context.go('/home');
    } catch (e) {
      if (mounted) {
        final message = e.toString().contains('already registered')
            ? 'This Student ID is already registered'
            : e.toString();
        CustomSnackBar.showError(context, message);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Complete Profile'),
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'One-time profile setup',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Please complete your student details to continue.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  CustomTextField(
                    controller: _nameController,
                    labelText: 'Name',
                    prefixIcon: Icons.person,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                  ),
                  CustomTextField(
                    controller: _studentIdController,
                    labelText: 'Student ID',
                    prefixIcon: Icons.badge,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Student ID is required' : null,
                  ),
                  DropdownButtonFormField<String>(
                    value: _selectedYear,
                    decoration: const InputDecoration(
                      labelText: 'Year of Study',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.school),
                    ),
                    items: _yearOptions
                        .map((year) => DropdownMenuItem(value: year, child: Text(year)))
                        .toList(),
                    onChanged: (value) => setState(() => _selectedYear = value),
                    validator: (value) => value == null ? 'Year is required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    initialValue: _course,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Course',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.menu_book),
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _phoneController,
                    labelText: 'Phone Number (WhatsApp)',
                    prefixIcon: Icons.phone,
                    keyboardType: TextInputType.phone,
                    validator: _validatePhone,
                  ),
                  const SizedBox(height: 28),
                  PrimaryButton(
                    text: 'Submit',
                    onPressed: _submit,
                    isLoading: _isSaving,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}



