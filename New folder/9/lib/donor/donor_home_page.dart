import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'create_post_page.dart'; // Adjust the import based on your file structure
import '../auth/auth_page.dart'; // Adjust the import based on your file structure
import 'donor_post_details_page.dart'; // Adjust the import based on your file structure

class DonorHomePage extends StatefulWidget {
  @override
  _DonorHomePageState createState() => _DonorHomePageState();
}

class _DonorHomePageState extends State<DonorHomePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<DocumentSnapshot> _posts = [];
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _fetchPosts();
  }

  Future<void> _fetchPosts() async {
    String currentUserEmail = _auth.currentUser!.email!;
    QuerySnapshot snapshot;

    if (_selectedCategory == 'All') {
      snapshot = await _firestore
          .collection('donates')
          .where('posted_by', isEqualTo: currentUserEmail)
          .get();
    } else {
      snapshot = await _firestore
          .collection('donates')
          .where('posted_by', isEqualTo: currentUserEmail)
          .where('category', isEqualTo: _selectedCategory)
          .get();
    }

    setState(() {
      _posts = snapshot.docs;
    });
  }

  Future<void> _logout() async {
    await _auth.signOut();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => AuthPage()),
      (Route<dynamic> route) => false,
    );
  }

  void _updateProfile() {
    Navigator.pushNamed(
        context, '/updateProfile'); // Adjust the route as needed
  }

  void _selectCategory(String category) {
    setState(() {
      _selectedCategory = category;
      _fetchPosts(); // Fetch posts again after changing category
    });
    Navigator.pop(context); // Close the drawer
  }

  Future<void> _refreshPosts() async {
    await _fetchPosts();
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
                'Donor Menu',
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
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DonorPostDetailsPage(
                        post: post.data() as Map<String, dynamic>),
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => CreatePostPage()),
          );
        },
        child: Icon(Icons.add),
        tooltip: 'Create Post',
      ),
    );
  }
}
