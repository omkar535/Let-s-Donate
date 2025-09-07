import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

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
  final FirebaseAuth _auth = FirebaseAuth.instance;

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
        print(
            'Uploading image: ${image.path}'); // Log the path of the image being uploaded

        // Create a unique file name
        String fileName =
            '${DateTime.now().millisecondsSinceEpoch}_${image.path.split('/').last}';

        // Create a reference to Firebase Storage
        Reference storageRef =
            FirebaseStorage.instance.ref().child('uploads/$fileName');

        // Upload the image file
        UploadTask uploadTask = storageRef.putFile(image);
        uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
          double progress =
              (snapshot.bytesTransferred / snapshot.totalBytes) * 100;
          print('Upload progress: $progress%');
        });

        TaskSnapshot taskSnapshot = await uploadTask;
        String downloadUrl = await taskSnapshot.ref.getDownloadURL();
        imageUrls.add(downloadUrl);
        print('Image uploaded: $downloadUrl');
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
      _formKey.currentState!.save();

      User? currentUser = _auth.currentUser;
      if (currentUser == null) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('User not authenticated. Please log in.')));
        return;
      }

      String donorEmail = currentUser.email ?? '';

      try {
        print('Starting image upload...');
        List<String> imageUrls = await _uploadImages();

        // Create post data
        final postData = {
          'title': _title,
          'details': _details,
          'category': _selectedCategory,
          'date': _date,
          'images': imageUrls,
          'accepted_by': null,
          'accepted_time': null,
          'items': _items,
          'posted_by': donorEmail,
        };

        // Save the post to Firestore
        print('Saving post data to Firestore...');
        await FirebaseFirestore.instance.collection('donates').add(postData);

        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Post created successfully!')));
        Navigator.pop(context);
      } catch (e) {
        print('Error saving post: $e');
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error saving post: $e')));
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
