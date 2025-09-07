import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../NGO/ngo_home_page.dart';
import '../donor/donor_home_page.dart';

class AuthPage extends StatefulWidget {
  @override
  _AuthPageState createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _ngoNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _contactNumberController = TextEditingController();
  File? _documentFile;

  bool isLogin = true;
  bool isLoading = false;
  bool isNgoRole = true;

  bool _isValidEmail(String email) {
    String pattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
    RegExp regex = RegExp(pattern);
    return regex.hasMatch(email);
  }

  Future<void> _registerUser() async {
    setState(() {
      isLoading = true;
    });

    if (!_isValidEmail(_emailController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter a valid email address.')),
      );
      setState(() {
        isLoading = false;
      });
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Passwords do not match.')),
      );
      setState(() {
        isLoading = false;
      });
      return;
    }

    try {
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      User? user = userCredential.user;

      if (user != null) {
        await user.sendEmailVerification(); // Send verification email

        // Store user data in Firestore
        if (isNgoRole) {
          await _firestore.collection('NGOs').doc(user.uid).set({
            'name': _ngoNameController.text,
            'email': _emailController.text.trim(),
            'contactNumber': _contactNumberController.text,
            'address': _addressController.text,
            'pincode': _pincodeController.text,
            'document': _documentFile?.path,
            'Verified': 'uvs',
          });
        } else {
          await _firestore.collection('donors').doc(user.uid).set({
            'email': _emailController.text.trim(),
            'contactNumber': _contactNumberController.text,
          });
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Registration successful! Please verify your email before logging in.')),
        );
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.message}')),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _loginUser() async {
    setState(() {
      isLoading = true;
    });

    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      User? user = userCredential.user;
      if (user != null && user.emailVerified) {
        if (isNgoRole) {
          // Check if user exists in the NGO collection
          DocumentSnapshot ngoSnapshot =
              await _firestore.collection('NGOs').doc(user.uid).get();

          if (ngoSnapshot.exists) {
            if (ngoSnapshot['Verified'] == 'uvs') {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('You are not yet verified.')),
              );
              await _auth.signOut(); // Sign out user
              setState(() {
                isLoading = false;
              });
              return;
            } else if (ngoSnapshot['Verified'] == 'verify') {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => NGOHomePage()),
              );
            }
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content:
                      Text('No NGO account found with these credentials.')),
            );
            await _auth.signOut();
          }
        } else {
          // Check if user exists in the Donor collection
          DocumentSnapshot donorSnapshot =
              await _firestore.collection('donors').doc(user.uid).get();

          if (donorSnapshot.exists) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => DonorHomePage()),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content:
                      Text('No Donor account found with these credentials.')),
            );
            await _auth.signOut();
          }
        }
      } else if (user != null && !user.emailVerified) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Please verify your email before logging in.')),
        );
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.message}')),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _pickDocument() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _documentFile = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isLogin ? 'Login' : 'Register'),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                isNgoRole = !isNgoRole;
              });
            },
            child: Text(
              isNgoRole ? 'Switch to Donor' : 'Switch to NGO',
              style: TextStyle(color: const Color.fromARGB(255, 171, 43, 246)),
            ),
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Center(
                child: Card(
                  elevation: 4,
                  margin: EdgeInsets.all(16.0),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Current Role: ${isNgoRole ? 'NGO' : 'Donor'}',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 20),
                        TextField(
                          controller: _emailController,
                          decoration: InputDecoration(labelText: 'Email'),
                        ),
                        TextField(
                          controller: _passwordController,
                          decoration: InputDecoration(labelText: 'Password'),
                          obscureText: true,
                        ),
                        if (!isLogin)
                          TextField(
                            controller: _confirmPasswordController,
                            decoration:
                                InputDecoration(labelText: 'Confirm Password'),
                            obscureText: true,
                          ),
                        if (!isLogin && isNgoRole) ...[
                          TextField(
                            controller: _ngoNameController,
                            decoration: InputDecoration(labelText: 'NGO Name'),
                          ),
                          TextField(
                            controller: _contactNumberController,
                            decoration:
                                InputDecoration(labelText: 'Contact Number'),
                          ),
                          TextField(
                            controller: _addressController,
                            decoration: InputDecoration(labelText: 'Address'),
                          ),
                          TextField(
                            controller: _pincodeController,
                            decoration: InputDecoration(labelText: 'Pincode'),
                          ),
                          TextButton(
                            onPressed: _pickDocument,
                            child: Text('Upload Document'),
                          ),
                          if (_documentFile != null)
                            Text('Document Uploaded: ${_documentFile!.path}'),
                        ],
                        if (!isLogin && !isNgoRole) ...[
                          // Donor registration fields
                          TextField(
                            controller: _contactNumberController,
                            decoration:
                                InputDecoration(labelText: 'Contact Number'),
                          ),
                        ],
                        SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: isLogin ? _loginUser : _registerUser,
                          child: Text(isLogin ? 'Login' : 'Register'),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              isLogin = !isLogin;
                            });
                          },
                          child: Text(isLogin
                              ? "Don't have an account? Register"
                              : "Already have an account? Login"),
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
