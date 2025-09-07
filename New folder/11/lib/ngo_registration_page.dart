import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class NgoRegistrationPage extends StatefulWidget {
  @override
  _NgoRegistrationPageState createState() => _NgoRegistrationPageState();
}

class _NgoRegistrationPageState extends State<NgoRegistrationPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _addressController = TextEditingController();
  final _documentController =
      TextEditingController(); // For document URL or path

  bool isLoading = false;

  Future<void> _registerNgo() async {
    setState(() {
      isLoading = true;
    });
    try {
      // Register user
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );

      // Add NGO details to Firestore
      await _firestore.collection('ngos').add({
        'email': _emailController.text,
        'address': _addressController.text,
        'document': _documentController.text,
        'approved': false, // Initially set to false
        'uid': userCredential.user?.uid,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Registration submitted for approval.')),
      );

      // Send verification email
      await userCredential.user?.sendEmailVerification();

      // Navigate back to Auth Screen
      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('NGO Registration'),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _emailController,
                    decoration: InputDecoration(labelText: 'Email'),
                  ),
                  TextField(
                    controller: _passwordController,
                    decoration: InputDecoration(labelText: 'Password'),
                    obscureText: true,
                  ),
                  TextField(
                    controller: _addressController,
                    decoration: InputDecoration(labelText: 'Address'),
                  ),
                  TextField(
                    controller: _documentController,
                    decoration: InputDecoration(labelText: 'Document URL'),
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _registerNgo,
                    child: Text('Register'),
                  ),
                ],
              ),
            ),
    );
  }
}
