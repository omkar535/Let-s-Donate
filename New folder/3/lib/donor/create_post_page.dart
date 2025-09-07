import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class CreatePostPage extends StatefulWidget {
  @override
  _CreatePostPageState createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final _formKey = GlobalKey<FormState>();
  String _selectedCategory = 'Food';
  List<File> _images = [];
  String _title = '';
  String _details = '';
  String _date = DateFormat('yyyy-MM-dd – kk:mm').format(DateTime.now());
  List<Map<String, dynamic>> _items = [];

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImages() async {
    final pickedFiles = await _picker.pickMultiImage();
    if (pickedFiles != null) {
      setState(() {
        _images = pickedFiles.map((pickedFile) => File(pickedFile.path)).toList();
      });
    }
  }

  void _savePost() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final postData = {
        'title': _title,
        'details': _details,
        'category': _selectedCategory,
        'date': _date,
        'items': _items,
        'images': _images.map((image) => image.path).toList(), // Storing image paths for now
      };
      Navigator.pop(context, postData);
    }
  }

  void _addItem() {
    final itemNameController = TextEditingController();
    final itemQuantityController = TextEditingController();
    String selectedUnit = 'kg';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Add Item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: itemNameController,
                decoration: InputDecoration(labelText: 'Item Name'),
              ),
              TextField(
                controller: itemQuantityController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'Quantity'),
              ),
              DropdownButton<String>(
                value: selectedUnit,
                items: ['kg', 'liter', 'unit'].map((value) {
                  return DropdownMenuItem(value: value, child: Text(value));
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    selectedUnit = newValue!;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (itemNameController.text.isNotEmpty &&
                    itemQuantityController.text.isNotEmpty) {
                  setState(() {
                    _items.add({
                      'name': itemNameController.text,
                      'quantity': itemQuantityController.text,
                      'unit': selectedUnit,
                    });
                  });
                  Navigator.pop(context);
                }
              },
              child: Text('Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Create Post')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: <Widget>[
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                items: ['Food', 'Other'].map((category) {
                  return DropdownMenuItem(value: category, child: Text(category));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value!;
                  });
                },
                decoration: InputDecoration(labelText: 'Category'),
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Title'),
                validator: (value) => value!.isEmpty ? 'Please enter a title' : null,
                onSaved: (value) => _title = value!,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Details'),
                validator: (value) => value!.isEmpty ? 'Please enter details' : null,
                onSaved: (value) => _details = value!,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _pickImages,
                child: Text('Pick Images'),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _addItem,
                child: Text('Add Item'),
              ),
              SizedBox(height: 20),
              _items.isNotEmpty
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _items.map((item) {
                        return ListTile(
                          title: Text(item['name']),
                          subtitle: Text('${item['quantity']} ${item['unit']}'),
                        );
                      }).toList(),
                    )
                  : Text('No items added yet'),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _savePost,
                child: Text('Save Post'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
