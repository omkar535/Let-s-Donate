import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class DonorPostDetailsPage extends StatelessWidget {
  final Map<String, dynamic> post;

  const DonorPostDetailsPage({Key? key, required this.post}) : super(key: key);

  String formatDate(Timestamp? timestamp) {
    if (timestamp != null) {
      return DateFormat('yyyy-MM-dd – HH:mm').format(timestamp.toDate());
    } else {
      return 'Unknown';
    }
  }

  Future<void> _deletePost(BuildContext context) async {
    String? postId = post['id'];

    if (postId != null) {
      await FirebaseFirestore.instance
          .collection('donates')
          .doc(postId)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Post deleted successfully!')),
      );

      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: Post ID is null')),
      );
    }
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
            Text('Title: ${post['title'] ?? 'No Title'}',
                style: TextStyle(fontSize: 20)),
            SizedBox(height: 10),
            Text('Uploaded on: ${formatDate(post['upload_time'])}'),
            SizedBox(height: 10),
            Text('Details: ${post['details'] ?? 'No Details'}'),
            SizedBox(height: 10),
            if (post['items'] != null && post['items'] is List) ...[
              Text('Items:', style: TextStyle(fontWeight: FontWeight.bold)),
              Column(
                children: List<Widget>.from(post['items'].map((item) {
                  return Text(
                      '${item['name']}: ${item['quantity']} ${item['unit']}');
                })),
              ),
            ],
            SizedBox(height: 10),
            if (post['accepted_by'] != null) ...[
              Text('Accepted by: ${post['accepted_by'] ?? 'Not Yet Accepted'}'),
              Text('Contact: ${post['accepted_contact'] ?? 'Not provided'}'),
              Text('Accepted on: ${post['accepted_time'] ?? ' '}'),
            ],
            SizedBox(height: 20),
            Text('Selected Images:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            if (post['images'] != null &&
                post['images'] is List &&
                post['images'].isNotEmpty) ...[
              SizedBox(
                height: 200,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: post['images'].length,
                  itemBuilder: (context, index) {
                    final imageUrl = post['images'][index];

                    // Logging the image URL for debugging
                    print('Image URL: $imageUrl');

                    // Ensure the URL is valid
                    if (imageUrl is String && imageUrl.isNotEmpty) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey,
                              child: Center(child: Text('Image not available')),
                            );
                          },
                        ),
                      );
                    } else {
                      return Container(
                        color: Colors.grey,
                        child: Center(child: Text('Invalid Image URL')),
                      );
                    }
                  },
                ),
              ),
            ],
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _deletePost(context),
              child: Text('Delete Post'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            ),
          ],
        ),
      ),
    );
  }
}
