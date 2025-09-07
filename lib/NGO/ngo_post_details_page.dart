import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:photo_view/photo_view.dart';

class NGOPostDetailsPage extends StatelessWidget {
  final String postId;

  const NGOPostDetailsPage({Key? key, required this.postId}) : super(key: key);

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

          bool isAccepted = acceptedBy != null;

          User? user = FirebaseAuth.instance.currentUser;
          String? ngoName;

          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection('NGOs')
                .doc(user!.uid)
                .get(),
            builder: (context, ngoSnapshot) {
              if (ngoSnapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              if (ngoSnapshot.hasData) {
                ngoName = ngoSnapshot.data!['name'];
              }

              bool canCancel = isAccepted &&
                  acceptedBy == ngoName &&
                  acceptedAt != null &&
                  DateTime.now().difference(acceptedAt).inMinutes < 5;

              return SingleChildScrollView(
                // Wrap the content in SingleChildScrollView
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
                      Text(
                          'Accepted by: ${isAccepted ? acceptedBy : 'Not accepted yet'}'),
                      if (isAccepted && acceptedAt != null)
                        Text('Accepted at: ${acceptedAt.toLocal()}'),
                      SizedBox(height: 10),
                      Text('Images:', style: TextStyle(fontSize: 18)),
                      SizedBox(height: 10),
                      images.isNotEmpty
                          ? GestureDetector(
                              onTap: () =>
                                  _showImageGallery(context, images, 0),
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
                      Spacer(),
                      if (!isAccepted)
                        Row(
                          children: [
                            ElevatedButton(
                              onPressed: () => _acceptPost(context),
                              child: Text('Accept Post'),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green),
                            ),
                            SizedBox(width: 10),
                            ElevatedButton(
                              onPressed: () => _rejectPost(context),
                              child: Text('Reject Post'),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red),
                            ),
                          ],
                        )
                      else if (canCancel)
                        ElevatedButton(
                          onPressed: () => _cancelAcceptance(context),
                          child: Text('Cancel Acceptance'),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange),
                        )
                      else
                        Text(
                            'This post has already been accepted by $acceptedBy.')
                    ],
                  ),
                ),
              );
            },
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

  Future<void> _acceptPost(BuildContext context) async {
    try {
      User? user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        DocumentSnapshot ngoSnapshot = await FirebaseFirestore.instance
            .collection('NGOs')
            .doc(user.uid)
            .get();

        if (ngoSnapshot.exists) {
          String ngoName = ngoSnapshot['name'];

          await FirebaseFirestore.instance
              .collection('donates')
              .doc(postId)
              .update({
            'accepted_by': ngoName,
            'accepted_at': Timestamp.now(),
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Post accepted successfully.')),
          );

          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to fetch NGO details.')),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to accept post: $e')),
      );
    }
  }

  Future<void> _rejectPost(BuildContext context) async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('You chose to reject this post.')),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to reject post: $e')),
      );
    }
  }

  Future<void> _cancelAcceptance(BuildContext context) async {
    try {
      await FirebaseFirestore.instance
          .collection('donates')
          .doc(postId)
          .update({
        'accepted_by': null,
        'accepted_at': null,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Acceptance canceled successfully.')),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to cancel acceptance: $e')),
      );
    }
  }
}
