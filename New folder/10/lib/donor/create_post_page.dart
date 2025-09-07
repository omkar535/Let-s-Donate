import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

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
  String _contactNumber = '';
  String _address = '';
  String _pincode = '';
  String _date = DateFormat('yyyy-MM-dd – kk:mm').format(DateTime.now());
  List<Map<String, dynamic>> _items = [];
  bool _isLoading = false; // Track loading state

  final ImagePicker _picker = ImagePicker();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Cloudinary configuration
  final String cloudinaryUrl =
      'https://api.cloudinary.com/v1_1/dkzmtzgj9/image/upload';
  final String uploadPreset = 'lets_donate';

  Future<void> _pickImages() async {
    final pickedFiles = await _picker.pickMultiImage();
    if (pickedFiles != null) {
      setState(() {
        _images =
            pickedFiles.map((pickedFile) => File(pickedFile.path)).toList();
      });
    }
  }

  Future<List<String>> _uploadImages() async {
    List<String> imageUrls = [];

    try {
      for (var image in _images) {
        print('Uploading image: ${image.path}');

        var request = http.MultipartRequest('POST', Uri.parse(cloudinaryUrl))
          ..fields['upload_preset'] = uploadPreset
          ..files.add(await http.MultipartFile.fromPath('file', image.path));

        var response = await request.send();
        var responseData = await http.Response.fromStream(response);

        if (response.statusCode == 200) {
          var jsonResponse = jsonDecode(responseData.body);
          String downloadUrl = jsonResponse['secure_url'];
          imageUrls.add(downloadUrl);
          print('Image uploaded: $downloadUrl');
        } else {
          print('Failed to upload image: ${responseData.body}');
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text('Error uploading image: ${responseData.body}')));
        }
      }
    } catch (e) {
      print('Error uploading images: $e');
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error uploading images: $e')));
    }

    return imageUrls;
  }

  Future<void> _savePost() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true; // Show loading indicator
      });

      _formKey.currentState!.save();
      User? currentUser = _auth.currentUser;
      if (currentUser == null) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('User not authenticated. Please log in.')));
        setState(() {
          _isLoading = false; // Stop loading if error
        });
        return;
      }

      String donorEmail = currentUser.email ?? '';

      try {
        List<String> imageUrls = await _uploadImages();

        final postData = {
          'title': _title,
          'details': _details,
          'contact_number': _contactNumber,
          'address': _address,
          'pincode': _pincode,
          'category': _selectedCategory,
          'date': _date,
          'images': imageUrls,
          'accepted_by': null,
          'accepted_at': null,
          'items': _items,
          'posted_by': donorEmail,
        };

        await FirebaseFirestore.instance.collection('donates').add(postData);

        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Post created successfully!')));
        setState(() {
          _isLoading = false; // Stop loading after success
        });
        Navigator.pop(context);
      } catch (e) {
        print('Error saving post: $e');
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error saving post: $e')));
        setState(() {
          _isLoading = false; // Stop loading if error
        });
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
                TextFormField(
                  decoration: InputDecoration(labelText: 'Contact Number'),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter a contact number';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    _contactNumber = value!;
                  },
                ),
                TextFormField(
                  decoration: InputDecoration(labelText: 'Address'),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter an address';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    _address = value!;
                  },
                ),
                TextFormField(
                  decoration: InputDecoration(labelText: 'Pincode'),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter a pincode';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    _pincode = value!;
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
                            title: Text(
                                '${item['name']} - ${item['quantity']} ${item['unit']}'),
                          );
                        }).toList(),
                      )
                    : Container(),
                SizedBox(height: 20),
                _isLoading
                    ? CircularProgressIndicator() // Show loading indicator
                    : ElevatedButton(
                        onPressed: _savePost,
                        child: Text('Submit Post'),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
