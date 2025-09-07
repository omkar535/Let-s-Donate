import '../auth/auth_page.dart'; // Ensure AuthPage is correctly imported
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'ngo_post_details_page.dart'; // Import your NGOPostDetailsPage
import 'package:firebase_auth/firebase_auth.dart'; // Import Firebase Auth

class NGOHomePage extends StatefulWidget {
  @override
  _NGOHomePageState createState() => _NGOHomePageState();
}

class _NGOHomePageState extends State<NGOHomePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String selectedCategory = 'All'; // Default category

  Future<String?> _getUserEmail() async {
    User? user = _auth.currentUser;
    if (user != null) {
      // Get user email from Firestore collection 'NGOs'
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('NGOs')
          .doc(user.uid)
          .get();

      // Check if the document exists
      if (doc.exists) {
        return doc['email']; // Assuming 'email' is the field name in Firestore
      } else {
        return 'User document does not exist.';
      }
    }
    return null; // If user is not logged in
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('NGO Home'),
      ),
      drawer: Drawer(
        child: FutureBuilder<String?>(
          // FutureBuilder for user email
          future: _getUserEmail(),
          builder: (context, snapshot) {
            return Column(
              children: [
                // User Profile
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
                // Drawer Items
                ListTile(
                  leading: Icon(Icons.list),
                  title: Text('All Posts'),
                  onTap: () {
                    setState(() {
                      selectedCategory = 'All'; // Set category to All
                    });
                    Navigator.pop(context); // Close the drawer
                  },
                ),
                ListTile(
                  leading: Icon(Icons.fastfood),
                  title: Text('Food'),
                  onTap: () {
                    setState(() {
                      selectedCategory = 'Food'; // Set category to Food
                    });
                    Navigator.pop(context); // Close the drawer
                  },
                ),
                ListTile(
                  leading: Icon(Icons.other_houses),
                  title: Text('Others'),
                  onTap: () {
                    setState(() {
                      selectedCategory = 'Other'; // Set category to Others
                    });
                    Navigator.pop(context); // Close the drawer
                  },
                ),
                Spacer(), // Add space to push logout to the bottom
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
        // StreamBuilder for posts
        stream: FirebaseFirestore.instance.collection('donates').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text('No posts available.'));
          }

          // Filter posts based on the selected category
          var filteredPosts = selectedCategory == 'All'
              ? snapshot.data!.docs
              : snapshot.data!.docs
                  .where((post) => post['category'] == selectedCategory)
                  .toList();

          return SingleChildScrollView(
            // Wrap ListView in SingleChildScrollView
            child: Column(
              children: [
                ListView.builder(
                  shrinkWrap:
                      true, // Prevents ListView from taking infinite height
                  physics:
                      NeverScrollableScrollPhysics(), // Disable ListView scrolling
                  itemCount: filteredPosts.length,
                  itemBuilder: (context, index) {
                    var post = filteredPosts[index];
                    var images = post['images'] as List;
                    return Card(
                      elevation: 4,
                      margin:
                          EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => NGOPostDetailsPage(
                                  postId: post
                                      .id), // Ensure you have the correct details page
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
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
