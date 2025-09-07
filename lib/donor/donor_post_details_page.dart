import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:photo_view/photo_view.dart'; // Import photo_view package
// Ensure this import points to your AuthPage
// Ensure this import is correct

class DonorPostDetailsPage extends StatelessWidget {
  final String postId;

  const DonorPostDetailsPage({Key? key, required this.postId})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Post Details'),
        actions: [],
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future:
            FirebaseFirestore.instance.collection('donates').doc(postId).get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData) {
            return Center(child: Text('Post not found.'));
          }

          var post = snapshot.data!;
          var images = List<String>.from(post['images'] as List);
          var items = post['items'] as List;
          var address = post['address'] ?? 'N/A';
          var pincode = post['pincode'] ?? 'N/A';
          var contactNumber = post['contact_number'] ?? 'N/A';
          var acceptedBy = post['accepted_by'];
          var acceptedAt = post['accepted_at'] != null
              ? (post['accepted_at'] as Timestamp).toDate()
              : null;

          // Set default values if the post is not accepted
          if (acceptedBy == null) {
            acceptedBy = 'Not accepted yet';
            acceptedAt = null; // If not accepted, no accepted time
          }

          return SingleChildScrollView(
            // Added scrolling here
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(post['title'], style: TextStyle(fontSize: 24)),
                  SizedBox(height: 10),
                  Text(post['details'] ?? 'No details available.'),
                  SizedBox(height: 10),
                  Text('Contact Number: $contactNumber'),
                  SizedBox(height: 10),
                  Text('Address: $address, Pincode: $pincode'),
                  SizedBox(height: 10),
                  Text('Accepted by: $acceptedBy'), // Display accepted by
                  if (acceptedAt != null)
                    Text('Accepted at: ${acceptedAt.toLocal()}')
                  else
                    Text('Accepted at: Not available'), // If not accepted
                  SizedBox(height: 10),
                  Text('Images:', style: TextStyle(fontSize: 18)),
                  SizedBox(height: 10),
                  images.isNotEmpty
                      ? GestureDetector(
                          onTap: () => _showImageGallery(context, images, 0),
                          child: Container(
                            height: 200,
                            child: PageView.builder(
                              itemCount: images.length,
                              itemBuilder: (context, index) {
                                return Image.network(
                                  images[index],
                                  fit: BoxFit.cover,
                                );
                              },
                            ),
                          ),
                        )
                      : Text('No images available.'),
                  SizedBox(height: 10),
                  Text('Items:', style: TextStyle(fontSize: 18)),
                  SizedBox(height: 10),
                  ...items.map((item) {
                    return ListTile(
                      title: Text(item['name']),
                      subtitle: Text('${item['quantity']} ${item['unit']}'),
                    );
                  }).toList(),
                  SizedBox(height: 10), // Add space before delete button
                  ElevatedButton(
                    onPressed: () => _deletePost(context),
                    child: Text('Delete Post'),
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showImageGallery(
      BuildContext context, List<String> images, int initialIndex) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          child: Container(
            height: MediaQuery.of(context).size.height * 0.8,
            child: PageView.builder(
              itemCount: images.length,
              controller: PageController(initialPage: initialIndex),
              itemBuilder: (context, index) {
                return Image.network(
                  images[index],
                  fit: BoxFit.cover,
                );
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> _deletePost(BuildContext context) async {
    try {
      // Show a confirmation dialog before deletion
      final confirmDelete = await showDialog<bool>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Confirm Deletion'),
            content: Text('Are you sure you want to delete this post?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text('Delete'),
              ),
            ],
          );
        },
      );

      // If the user confirmed the deletion
      if (confirmDelete == true) {
        await FirebaseFirestore.instance
            .collection('donates')
            .doc(postId)
            .delete();
        // Show a snackbar or a toast to confirm deletion
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Post deleted successfully.')),
        );
        // Navigate back or to the appropriate page
        Navigator.pop(context); // This will close the details page
      }
    } catch (e) {
      // Handle any errors that occur during deletion
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete post: $e')),
      );
    }
  }
}
