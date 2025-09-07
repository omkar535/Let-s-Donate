import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NgoPostDetailsPage extends StatelessWidget {
  final Map<String, dynamic> post;

  const NgoPostDetailsPage({Key? key, required this.post}) : super(key: key);

  Future<void> _acceptPost(BuildContext context) async {
    final FirebaseFirestore _firestore = FirebaseFirestore.instance;

    if (post['accepted_by'] != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Post has already been accepted by ${post['accepted_by']}')),
      );
      return;
    }

    await _firestore.collection('donates').doc(post['id']).update({
      'accepted_by': 'NGO Name', // Replace with the actual NGO name
      'accepted_time': DateTime.now().toString(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Post accepted!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(post['title'] ?? 'Post Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Title: ${post['title'] ?? 'No Title'}', style: TextStyle(fontSize: 20)),
            SizedBox(height: 10),
            Text('Details: ${post['details'] ?? 'No Details'}'),
            SizedBox(height: 10),
            if (post['accepted_by'] != null)
              Text('Accepted by: ${post['accepted_by']} at ${post['accepted_time'] ?? 'unknown'}'),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _acceptPost(context),
              child: Text('Accept Post'),
            ),
            // Display images here
          ],
        ),
      ),
    );
  }
}
