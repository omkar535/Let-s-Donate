import 'package:flutter/material.dart';

class NgoHomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('NGO Home'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text('Welcome, NGO!'),
            SizedBox(height: 20),
            // Add functionality for NGO
          ],
        ),
      ),
    );
  }
}
