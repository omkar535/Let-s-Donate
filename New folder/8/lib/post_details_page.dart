import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class PostDetailsPage extends StatelessWidget {
  final String postId;

  PostDetailsPage({required this.postId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Post Details'),
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('donations')
            .doc(postId)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error fetching post details.'));
          }

          var post = snapshot.data!;
          String title = post['title'];
          String details = post['details'];

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style:
                        TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                SizedBox(height: 16),
                Text(details, style: TextStyle(fontSize: 16)),
                SizedBox(height: 32),

                // NGO-side action buttons (Accept/Reject)
                if (isNgo(
                    context)) // Assuming a function that checks if user is an NGO
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: () async {
                          await FirebaseFirestore.instance
                              .collection('donations')
                              .doc(postId)
                              .update({
                            'status': 'Accepted',
                            'acceptedBy':
                                'NGO Name', // Replace with actual NGO name
                          });
                          Navigator.pop(context);
                        },
                        child: Text('Accept'),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          await FirebaseFirestore.instance
                              .collection('donations')
                              .doc(postId)
                              .update({
                            'status': 'Rejected',
                          });
                          Navigator.pop(context);
                        },
                        child: Text('Reject'),
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  bool isNgo(BuildContext context) {
    // Logic to check if the current user is an NGO (you can base this on user role, etc.)
    return true; // Placeholder for the example
  }
}
