import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../models/rental_model.dart';
import '../providers/rentals_provider.dart';

class AddEditRentalScreen extends ConsumerStatefulWidget {
  const AddEditRentalScreen({super.key});

  @override
  ConsumerState<AddEditRentalScreen> createState() => _AddEditRentalScreenState();
}

class _AddEditRentalScreenState extends ConsumerState<AddEditRentalScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  
  String _title = '';
  double _rent = 0.0;
  String _location = '';
  String _amenities = '';
  String _roommatePreference = 'Any';
  List<File> _imageFiles = [];
  bool _isLoading = false;

  Future<void> _pickImages() async {
    final pickedFiles = await _picker.pickMultiImage(imageQuality: 70);
    if (pickedFiles.isNotEmpty) {
      setState(() {
        _imageFiles.addAll(pickedFiles.map((x) => File(x.path)));
      });
    }
  }

  Future<void> _saveItem() async {
    if (_formKey.currentState!.validate()) {
      if (_imageFiles.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add at least one property image')));
        return;
      }
      
      _formKey.currentState!.save();
      setState(() => _isLoading = true);

      try {
        final item = RentalItem(
          id: '',
          title: _title,
          rent: _rent,
          location: _location,
          amenities: _amenities,
          roommatePreference: _roommatePreference,
          imageUrls: [],
          ownerId: 'dummy_user', // Replace with auth context
        );

        await ref.read(rentalsServiceProvider).addItem(item, _imageFiles);

        if (mounted) {
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('List a Property')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ElevatedButton.icon(
                    onPressed: _pickImages,
                    icon: const Icon(Icons.add_a_photo),
                    label: const Text('Add Property Photos'),
                  ),
                  if (_imageFiles.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 100,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _imageFiles.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(_imageFiles[index], width: 100, height: 100, fit: BoxFit.cover),
                                ),
                                Positioned(
                                  top: 0, right: 0,
                                  child: GestureDetector(
                                    onTap: () => setState(() => _imageFiles.removeAt(index)),
                                    child: Container(color: Colors.black54, child: const Icon(Icons.close, color: Colors.white, size: 20)),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Listing Title'),
                    validator: (v) => v!.isEmpty ? 'Enter title' : null,
                    onSaved: (v) => _title = v!,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Monthly Rent (₹)'),
                    keyboardType: TextInputType.number,
                    validator: (v) => v!.isEmpty || double.tryParse(v) == null ? 'Valid rent required' : null,
                    onSaved: (v) => _rent = double.parse(v!),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Location / Address'),
                    validator: (v) => v!.isEmpty ? 'Enter location' : null,
                    onSaved: (v) => _location = v!,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Amenities (Wi-Fi, AC, config)'),
                    maxLines: 2,
                    validator: (v) => v!.isEmpty ? 'Enter amenities' : null,
                    onSaved: (v) => _amenities = v!,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _roommatePreference,
                    decoration: const InputDecoration(labelText: 'Roommate Preference'),
                    items: ['Any', 'Male Only', 'Female Only', 'No Roommates']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => _roommatePreference = v!),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(onPressed: _saveItem, child: const Text('Post Rental')),
                ],
              ),
            ),
    );
  }
}
