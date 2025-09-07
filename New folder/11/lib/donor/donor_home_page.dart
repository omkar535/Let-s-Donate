import '../auth/auth_page.dart'; // Ensure AuthPage is correctly imported
import 'create_post_page.dart'; // Import your CreatePostPage
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'donor_post_details_page.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Import Firebase Auth

class DonorHomePage extends StatefulWidget {
  @override
  _DonorHomePageState createState() => _DonorHomePageState();
}

class _DonorHomePageState extends State<DonorHomePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String _currentCategory = 'All Posts'; // Default category

  Future<String?> _getUserEmail() async {
    User? user = _auth.currentUser;
    if (user != null) {
      // Get user email from Firestore collection 'donors'
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('donors')
          .doc(user.uid)
          .get();
      return doc['email']; // Assuming 'email' is the field name in Firestore
    }
    return null; // If user is not logged in
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Donor Home'),
      ),
      drawer: Drawer(
        child: FutureBuilder<String?>(
          future: _getUserEmail(),
          builder: (context, snapshot) {
            return Column(
              children: [
                UserAccountsDrawerHeader(
                  accountName: Text('User ID'), // Placeholder for user name
                  accountEmail: Text(
                    snapshot.connectionState == ConnectionState.waiting
                        ? 'Loading...' // Show loading text
                        : snapshot.data ?? 'No email found',
                  ),
                  currentAccountPicture: CircleAvatar(
                    backgroundImage: NetworkImage(
                      'https://via.placeholder.com/150', // Replace with actual profile image URL
                    ),
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.list),
                  title: Text('All Posts'),
                  onTap: () {
                    Navigator.pop(context); // Close the drawer
                    setState(() {
                      _currentCategory =
                          'All Posts'; // Set category to All Posts
                    });
                  },
                ),
                ListTile(
                  leading: Icon(Icons.fastfood),
                  title: Text('Food'),
                  onTap: () {
                    Navigator.pop(context); // Close the drawer
                    setState(() {
                      _currentCategory = 'Food'; // Set category to Food
                    });
                  },
                ),
                ListTile(
                  leading: Icon(Icons.other_houses),
                  title: Text('Others'),
                  onTap: () {
                    Navigator.pop(context); // Close the drawer
                    setState(() {
                      _currentCategory = 'Others'; // Set category to Others
                    });
                  },
                ),
                Spacer(),
                ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Logout'),
                  onTap: () async {
                    await FirebaseAuth.instance.signOut();
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                          builder: (context) =>
                              AuthPage()), // Redirect to AuthPage
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('donates').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text('No posts available.'));
          }

          // Filter posts based on the selected category
          var filteredPosts = snapshot.data!.docs.where((post) {
            if (_currentCategory == 'All Posts') {
              return true; // Show all posts
            }
            if (_currentCategory == 'Food') {
              return post['category'] ==
                  'Food'; // Adjust based on your Firestore structure
            }
            if (_currentCategory == 'Others') {
              return post['category'] ==
                  'Others'; // Adjust based on your Firestore structure
            }
            return false;
          }).toList();

          return ListView.builder(
            itemCount: filteredPosts.length,
            itemBuilder: (context, index) {
              var post = filteredPosts[index];
              var images = post['images'] as List;
              return Card(
                elevation: 4,
                margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            DonorPostDetailsPage(postId: post.id),
                      ),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        height: 200,
                        child: images.isNotEmpty
                            ? Image.network(images[0], fit: BoxFit.cover)
                            : Placeholder(),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          post['title'],
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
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
