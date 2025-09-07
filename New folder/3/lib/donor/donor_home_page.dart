import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'create_post_page.dart';
import '../auth/auth_page.dart';

class DonorHomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Donor Home Page'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => AuthPage()),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Text('Welcome to the Donor Home Page!'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final postData = await Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => CreatePostPage()),
          );
          if (postData != null) {
            await FirebaseFirestore.instance.collection('donates').add(postData);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Post uploaded successfully')),
            );
          }
        },
        child: Icon(Icons.add),
        tooltip: 'Create Post',
      ),
    );
  }
}
