import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/book_model.dart';
import '../providers/books_provider.dart';
import '../../../providers/auth_provider.dart';

class AddEditBookScreen extends ConsumerStatefulWidget {
  const AddEditBookScreen({super.key});

  @override
  ConsumerState<AddEditBookScreen> createState() => _AddEditBookScreenState();
}

class _AddEditBookScreenState extends ConsumerState<AddEditBookScreen> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  String _author = '';
  String _subject = '';
  String _description = '';
  String _condition = 'Good';
  String _type = 'Sell';
  double _price = 0.0;
  File? _selectedPdf;
  bool _isLoading = false;

  Future<void> _pickPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedPdf = File(result.files.single.path!);
      });
    }
  }

  Future<void> _saveBook() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() => _isLoading = true);

      try {
        final book = Book(
          id: '',
          title: _title,
          author: _author,
          subject: _subject,
          description: _description,
          condition: _condition,
          type: _type,
          price: _type == 'Free' ? 0 : _price,
          ownerId: ref.read(currentUserProvider).value?.uid ?? 'unknown',
        );

        await ref.read(booksServiceProvider).addBook(book, _selectedPdf);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Book added successfully!')),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to add book: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('List a Book')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'Book Title'),
                      validator: (value) => value!.isEmpty ? 'Enter a title' : null,
                      onSaved: (value) => _title = value!,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'Author'),
                      validator: (value) => value!.isEmpty ? 'Enter author' : null,
                      onSaved: (value) => _author = value!,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'Subject'),
                      validator: (value) => value!.isEmpty ? 'Enter subject' : null,
                      onSaved: (value) => _subject = value!,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'Description'),
                      maxLines: 3,
                      validator: (value) => value!.isEmpty ? 'Enter description' : null,
                      onSaved: (value) => _description = value!,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _condition,
                      decoration: const InputDecoration(labelText: 'Condition'),
                      items: ['New', 'Like New', 'Good', 'Acceptable', 'Poor']
                          .map((label) => DropdownMenuItem(value: label, child: Text(label)))
                          .toList(),
                      onChanged: (value) => setState(() => _condition = value!),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _type,
                      decoration: const InputDecoration(labelText: 'Listing Type'),
                      items: ['Sell', 'Rent', 'Free']
                          .map((label) => DropdownMenuItem(value: label, child: Text(label)))
                          .toList(),
                      onChanged: (value) => setState(() => _type = value!),
                    ),
                    if (_type != 'Free') const SizedBox(height: 16),
                    if (_type != 'Free')
                      TextFormField(
                        decoration: const InputDecoration(labelText: 'Price (₹)'),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Enter a price';
                          if (double.tryParse(value) == null) return 'Enter valid number';
                          return null;
                        },
                        onSaved: (value) => _price = double.parse(value!),
                      ),
                    const SizedBox(height: 24),
                    OutlinedButton.icon(
                      onPressed: _pickPdf,
                      icon: const Icon(Icons.picture_as_pdf),
                      label: Text(_selectedPdf != null ? 'PDF Selected' : 'Attach Digital Copy (PDF Optional)'),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _saveBook,
                      child: const Text('Save Listing'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
