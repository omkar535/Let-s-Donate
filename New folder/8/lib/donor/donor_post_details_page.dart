import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; // Import the intl package for date formatting

class DonorPostDetailsPage extends StatelessWidget {
  final Map<String, dynamic> post;

  const DonorPostDetailsPage({Key? key, required this.post}) : super(key: key);

  String formatDate(Timestamp? timestamp) {
    if (timestamp != null) {
      return DateFormat('yyyy-MM-dd – HH:mm').format(timestamp.toDate());
    } else {
      return 'Unknown'; // Return 'Unknown' if timestamp is null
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
            // Displaying items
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
            if (post['images'] != null && post['images'] is List) ...[
              SizedBox(
                height: 200,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: post['images'].length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: Image.network(
                        post['images'][index],
                        fit: BoxFit.cover,
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
