import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../models/marketplace_model.dart';
import '../providers/marketplace_provider.dart';

class AddEditMarketplaceScreen extends ConsumerStatefulWidget {
  const AddEditMarketplaceScreen({super.key});

  @override
  ConsumerState<AddEditMarketplaceScreen> createState() => _AddEditMarketplaceScreenState();
}

class _AddEditMarketplaceScreenState extends ConsumerState<AddEditMarketplaceScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  
  String _title = '';
  String _description = '';
  String _category = 'Electronics';
  String _type = 'Sell';
  String _condition = 'Good';
  double _price = 0.0;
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
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add at least one image')));
        return;
      }
      
      _formKey.currentState!.save();
      setState(() => _isLoading = true);

      try {
        final item = MarketplaceItem(
          id: '',
          title: _title,
          description: _description,
          category: _category,
          type: _type,
          condition: _condition,
          price: _price,
          imageUrls: [],
          ownerId: 'dummy_user',
        );

        await ref.read(marketplaceServiceProvider).addItem(item, _imageFiles);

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
      appBar: AppBar(title: const Text('List a Product')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ElevatedButton.icon(
                    onPressed: _pickImages,
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Add Photos'),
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
                  TextFormField(decoration: const InputDecoration(labelText: 'Title'), onSaved: (v) => _title = v!, validator: (v) => v!.isEmpty ? 'Enter title' : null),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _category,
                          decoration: const InputDecoration(labelText: 'Category'),
                          items: ['Vehicles', 'Electronics', 'Others'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                          onChanged: (v) => setState(() => _category = v!),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _type,
                          decoration: const InputDecoration(labelText: 'Type'),
                          items: ['Sell', 'Rent'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                          onChanged: (v) => setState(() => _type = v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _condition,
                          decoration: const InputDecoration(labelText: 'Condition'),
                          items: ['New', 'Like New', 'Good', 'Fair', 'Poor'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                          onChanged: (v) => setState(() => _condition = v!),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          decoration: const InputDecoration(labelText: 'Price (₹)'),
                          keyboardType: TextInputType.number,
                          validator: (v) => v!.isEmpty || double.tryParse(v) == null ? 'Valid price required' : null,
                          onSaved: (v) => _price = double.parse(v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Description'),
                    maxLines: 4,
                    validator: (v) => v!.isEmpty ? 'Enter description' : null,
                    onSaved: (v) => _description = v!,
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(onPressed: _saveItem, child: const Text('Publish Listing')),
                ],
              ),
            ),
    );
  }
}
