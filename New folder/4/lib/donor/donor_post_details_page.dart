import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DonorPostDetailsPage extends StatelessWidget {
  final Map<String, dynamic> post;

  const DonorPostDetailsPage({Key? key, required this.post}) : super(key: key);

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
            Text('Title: ${post['title'] ?? 'No Title'}',
                style: TextStyle(fontSize: 20)),
            SizedBox(height: 10),
            Text('Details: ${post['details'] ?? 'No Details'}'),
            SizedBox(height: 10),
            if (post['accepted_by'] != null)
              Text(
                  'Accepted by: ${post['accepted_by']} at ${post['accepted_time'] ?? 'unknown'}'),
            // Add logic to display images
            SizedBox(height: 20),
            Text('Selected Images:'),
            // Here you would display the images based on the URLs saved in Firestore
            // For simplicity, we can just display placeholders
            SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
