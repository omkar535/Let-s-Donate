import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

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
  List<Map<String, dynamic>> _items = []; // List to store items

  final ImagePicker _picker = ImagePicker();
  final FirebaseAuth _auth = FirebaseAuth.instance; // Initialize Firebase Auth

  Future<void> _pickImages() async {
    final pickedFiles = await _picker.pickMultiImage();
    if (pickedFiles != null) {
      setState(() {
        _images =
            pickedFiles.map((pickedFile) => File(pickedFile.path)).toList();
      });
    }
  }

  Future<void> _savePost() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      // Get the current user's email
      String? donorEmail = _auth.currentUser?.email;

      final postData = {
        'title': _title,
        'details': _details,
        'category': _selectedCategory,
        'date': _date,
        'images': _images.map((image) => image.path).toList(),
        'accepted_by': null, // Initially no NGO has accepted the post
        'accepted_time': null,
        'items': _items, // Store the items list
        'posted_by': donorEmail, // Add the donor's email
      };

      try {
        await FirebaseFirestore.instance.collection('donates').add(postData);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Post created successfully!')),
        );
        Navigator.pop(context); // Navigate back after saving the post
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving post: $e')),
        );
      }
    }
  }

  void _addItem() {
    final TextEditingController itemNameController = TextEditingController();
    final TextEditingController itemQuantityController =
        TextEditingController();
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
                items: <String>['kg', 'liter', 'unit'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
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
      appBar: AppBar(
        title: Text('Create Post'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: <Widget>[
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  items: ['Food', 'Other'].map((String category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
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
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter a title';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    _title = value!;
                  },
                ),
                TextFormField(
                  decoration: InputDecoration(labelText: 'Details'),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter details';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    _details = value!;
                  },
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
                            title: Text('${item['name']}'),
                            subtitle:
                                Text('${item['quantity']} ${item['unit']}'),
                          );
                        }).toList(),
                      )
                    : Text('No items added yet'),
                SizedBox(height: 20),
                Text('Selected Images:'),
                SizedBox(height: 10),
                _images.isNotEmpty
                    ? Container(
                        height: 100,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _images.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: Image.file(
                                _images[index],
                                width: 100,
                                fit: BoxFit.cover,
                              ),
                            );
                          },
                        ),
                      )
                    : Text('No images selected'),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _savePost,
                  child: Text('Save Post'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
