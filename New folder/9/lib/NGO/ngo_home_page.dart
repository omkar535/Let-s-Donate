import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NGOHomePage extends StatefulWidget {
  @override
  _NGOHomePageState createState() => _NGOHomePageState();
}

class _NGOHomePageState extends State<NGOHomePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<DocumentSnapshot> _posts = [];

  @override
  void initState() {
    super.initState();
    _fetchPosts();
  }

  Future<void> _fetchPosts() async {
    // Replace with your logic to fetch posts
  }

  Future<void> _refreshPosts() async {
    await _fetchPosts();
  }

  Future<void> _logout() async {
    await _auth.signOut();
    // Navigate to your login page
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('NGO Donations'),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshPosts,
        child: ListView.builder(
          itemCount: _posts.length,
          itemBuilder: (context, index) {
            final post = _posts[index];
            return ListTile(
              title: Text(post['title']),
              subtitle: Text(post['details']),
              onTap: () {
                // Navigate to the post details
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Logic for creating a new post
        },
        child: Icon(Icons.add),
        tooltip: 'Create Post',
      ),
    );
  }
}
