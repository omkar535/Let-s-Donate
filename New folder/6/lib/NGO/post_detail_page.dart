import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PostDetailPage extends StatefulWidget {
  final DocumentSnapshot post;

  PostDetailPage({required this.post});

  @override
  _PostDetailPageState createState() => _PostDetailPageState();
}

class _PostDetailPageState extends State<PostDetailPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? ngoName; // Variable to store NGO name
  bool _isLoading = false; // Loading state for accept button

  @override
  void initState() {
    super.initState();
    _getNgoName();
  }

  Future<void> _getNgoName() async {
    // Get the currently logged-in NGO's email
    String email = _auth.currentUser?.email ?? "";

    if (email.isNotEmpty) {
      try {
        DocumentSnapshot ngoDoc =
            await _firestore.collection('NGOs').doc(email).get();

        if (ngoDoc.exists) {
          setState(() {
            ngoName = ngoDoc['name']; // Assuming 'name' field exists
          });
        } else {
          print("No NGO document found for this email.");
        }
      } catch (e) {
        print("Error fetching NGO name: $e");
      }
    } else {
      print("No email found for the current user.");
    }
  }

  void _acceptPost() async {
    if (ngoName != null) {
      setState(() {
        _isLoading = true; // Set loading state to true
      });

      try {
        await _firestore.collection('donates').doc(widget.post.id).update({
          'accepted_by': ngoName, // Update with the fetched NGO name
          'accepted_time': FieldValue.serverTimestamp(),
        });

        // Optionally, show a success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Post accepted by $ngoName')),
        );

        Navigator.pop(context); // Navigate back after accepting
      } catch (e) {
        print("Error accepting post: $e"); // Log the error to console
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error accepting post: $e')),
        );
      } finally {
        setState(() {
          _isLoading = false; // Reset loading state
        });
      }
    } else {
      print("NGO name is null."); // Log if NGO name is not set
    }
  }

  void _rejectPost() async {
    // Logic for rejecting the post (if needed)
    Navigator.pop(context); // Navigate back after rejecting
  }

  @override
  Widget build(BuildContext context) {
    final postData = widget.post.data() as Map<String, dynamic>;
    final images = postData['images'] as List<dynamic>;

    return Scaffold(
      appBar: AppBar(
        title: Text(postData['title']),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Title: ${postData['title']}',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Category: ${postData['category']}',
                style: TextStyle(fontSize: 16)),
            SizedBox(height: 8),
            Text('Date: ${postData['date']}', style: TextStyle(fontSize: 16)),
            SizedBox(height: 8),
            Text('Details: ${postData['details']}',
                style: TextStyle(fontSize: 16)),
            SizedBox(height: 8),
            Text('Posted by: ${postData['posted_by']}',
                style: TextStyle(fontSize: 16)),
            SizedBox(height: 8),
            Text(
                'Accepted by: ${postData['accepted_by'] ?? 'Not accepted yet'}',
                style: TextStyle(fontSize: 16)),
            SizedBox(height: 16),
            Text('Items:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: postData['items']?.length ?? 0,
              itemBuilder: (context, index) {
                final item = postData['items'][index];
                return ListTile(
                  title: Text('${item['name']}'),
                  subtitle: Text('${item['quantity']} ${item['unit']}'),
                );
              },
            ),
            SizedBox(height: 16),
            Text('Images:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            images.isNotEmpty
                ? Container(
                    height: 100,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: images.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: Image.network(images[index],
                              width: 100, fit: BoxFit.cover),
                        );
                      },
                    ),
                  )
                : Text('No images available'),
            SizedBox(height: 20),
            if (postData['accepted_by'] ==
                null) // Show buttons only if not accepted
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ElevatedButton(
                    onPressed: _isLoading ? null : _acceptPost,
                    child: _isLoading
                        ? CircularProgressIndicator()
                        : Text('Accept'),
                  ),
                  ElevatedButton(
                    onPressed: _rejectPost,
                    child: Text('Reject'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
