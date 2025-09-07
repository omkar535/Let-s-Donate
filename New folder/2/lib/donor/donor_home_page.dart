import 'package:flutter/material.dart';

class DonorHomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Donor Home'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text('Welcome, Donor!'),
            SizedBox(height: 20),
            // Add functionality for Donor
          ],
        ),
      ),
    );
  }
}
