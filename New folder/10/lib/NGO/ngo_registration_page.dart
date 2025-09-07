import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NgoRegistrationPage extends StatefulWidget {
  @override
  _NgoRegistrationPageState createState() => _NgoRegistrationPageState();
}

class _NgoRegistrationPageState extends State<NgoRegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  String _ngoName = '';
  String _email = '';
  String _password = '';
  String _confirmPassword = '';
  String _address = '';
  File? _document;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickDocument() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _document = File(pickedFile.path);
      });
    }
  }

  Future<void> _registerNgo() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      // Create a new user in Firebase Auth
      try {
        UserCredential userCredential =
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _email,
          password: _password,
        );

        // Add NGO details to Firestore
        await FirebaseFirestore.instance
            .collection('ngos')
            .doc(userCredential.user?.uid)
            .set({
          'ngo_name': _ngoName,
          'email': _email,
          'address': _address,
          'document_path': _document?.path, // Save document path
        });

        // Navigate to a success page or home page
        Navigator.of(context).pop(); // Go back after successful registration
      } catch (e) {
        print(e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registration failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('NGO Registration'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  decoration: InputDecoration(labelText: 'NGO Name'),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter NGO name';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    _ngoName = value!;
                  },
                ),
                TextFormField(
                  decoration: InputDecoration(labelText: 'Email Address'),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter email';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    _email = value!;
                  },
                ),
                TextFormField(
                  decoration: InputDecoration(labelText: 'Password'),
                  obscureText: true,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter password';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    _password = value!;
                  },
                ),
                TextFormField(
                  decoration: InputDecoration(labelText: 'Confirm Password'),
                  obscureText: true,
                  validator: (value) {
                    if (value!.isEmpty || value != _password) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  decoration:
                      InputDecoration(labelText: 'Address with Pincode'),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter address';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    _address = value!;
                  },
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _pickDocument,
                  child: Text('Upload Valid Document'),
                ),
                SizedBox(height: 20),
                if (_document != null)
                  Text('Document selected: ${_document!.path.split('/').last}'),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _registerNgo,
                  child: Text('Register NGO'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
