import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'home_screen.dart';

class OTPScreen extends StatefulWidget {
  @override
  _OTPScreenState createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String _phoneNumber = '';
  String _countryCode = '+91'; // Default country code set to India
  String _verificationId = '';
  String _otp = '';
  bool otpSent = false;

  List<String> countryCodes = [
    '+91',
    '+1',
    '+44',
    '+61',
    '+971'
  ]; // Add more codes as needed

  void _verifyPhoneNumber() async {
    try {
      String fullPhoneNumber = _countryCode + _phoneNumber;
      await _auth.verifyPhoneNumber(
        phoneNumber: fullPhoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _auth.signInWithCredential(credential);
          Fluttertoast.showToast(msg: "Phone number automatically verified.");
        },
        verificationFailed: (FirebaseAuthException e) {
          Fluttertoast.showToast(msg: e.message!);
        },
        codeSent: (String verificationId, int? resendToken) {
          setState(() {
            otpSent = true;
            _verificationId = verificationId;
          });
          Fluttertoast.showToast(msg: "OTP sent to $fullPhoneNumber");
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
      );
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  void _verifyOTP() async {
    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: _verificationId,
        smsCode: _otp,
      );
      await _auth.signInWithCredential(credential);
      Fluttertoast.showToast(msg: "OTP Verified and User Signed In.");
      // Navigate to home page after successful login
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen()),
      );
    } catch (e) {
      Fluttertoast.showToast(msg: "Invalid OTP.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("OTP Login")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            DropdownButton<String>(
              value: _countryCode,
              items: countryCodes.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (newValue) {
                setState(() {
                  _countryCode = newValue!;
                });
              },
            ),
            TextField(
              decoration: InputDecoration(
                labelText: "Enter Phone Number",
                hintText: "Enter your phone number",
              ),
              onChanged: (value) {
                _phoneNumber = value;
              },
              keyboardType: TextInputType.phone,
            ),
            if (otpSent)
              TextField(
                decoration: InputDecoration(labelText: "Enter OTP"),
                onChanged: (value) {
                  _otp = value;
                },
                keyboardType: TextInputType.number,
              ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: otpSent ? _verifyOTP : _verifyPhoneNumber,
              child: Text(otpSent ? "Verify OTP" : "Send OTP"),
            ),
          ],
        ),
      ),
    );
  }
}
