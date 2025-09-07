import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../auth/auth_page.dart';
import 'post_detail_page.dart';

class NgoHomePage extends StatefulWidget {
  @override
  _NgoHomePageState createState() => _NgoHomePageState();
}

class _NgoHomePageState extends State<NgoHomePage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  late Future<List<DocumentSnapshot>> _postsFuture;
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _postsFuture = _fetchPosts();
  }

  Future<List<DocumentSnapshot>> _fetchPosts() async {
    QuerySnapshot snapshot;

    if (_selectedCategory == 'All') {
      snapshot = await _firestore.collection('donates').get();
    } else {
      snapshot = await _firestore
          .collection('donates')
          .where('category', isEqualTo: _selectedCategory)
          .get();
    }

    return snapshot.docs;
  }

  void _logout() async {
    try {
      await _auth.signOut();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
            builder: (context) =>
                AuthPage()), // Replace with your AuthPage widget
        (Route<dynamic> route) => false,
      );
    } catch (e) {
      print('Error logging out: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error logging out: $e')),
      );
    }
  }

  void _updateProfile() {
    Navigator.pushNamed(
        context, '/updateProfile'); // Adjust the route as needed
  }

  void _selectCategory(String category) {
    setState(() {
      _selectedCategory = category;
      _postsFuture = _fetchPosts(); // Fetch posts again after changing category
    });
    Navigator.pop(context); // Close the drawer
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${_selectedCategory} Donations'),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.blue,
              ),
              child: Text(
                'NGO Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
            ListTile(
              title: Text('Update Profile'),
              onTap: _updateProfile,
            ),
            ListTile(
              title: Text('Food Donations'),
              onTap: () => _selectCategory('Food'),
            ),
            ListTile(
              title: Text('Other Donations'),
              onTap: () => _selectCategory('Other'),
            ),
            ListTile(
              title: Text('All Donations'),
              onTap: () => _selectCategory('All'),
            ),
            Divider(),
            ListTile(
              title: Text('Logout'),
              onTap: _logout,
            ),
          ],
        ),
      ),
      body: FutureBuilder<List<DocumentSnapshot>>(
        future: _postsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final posts = snapshot.data!;
          return ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              return ListTile(
                title: Text(post['title']),
                subtitle: Text(post['details']),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PostDetailPage(post: post),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
