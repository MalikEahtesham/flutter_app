import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class OtpTestWidget extends StatefulWidget {
  const OtpTestWidget({super.key});

  @override
  State<OtpTestWidget> createState() => _OtpTestWidgetState();
}

class _OtpTestWidgetState extends State<OtpTestWidget> {
  final AuthService _authService = AuthService();
  final TextEditingController _otpController = TextEditingController();
  String _result = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('OTP Test')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _otpController,
              decoration: const InputDecoration(
                labelText: 'Enter OTP (try 123456)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                try {
                  // First create a mock user and send OTP
                  await _authService.signUp(
                    firstName: 'Test',
                    lastName: 'User',
                    email: 'test@example.com',
                    password: 'password123',
                  );
                  
                  // Now try to verify with the entered OTP
                  final result = await _authService.verifyEmail(
                    otp: _otpController.text,
                  );
                  
                  setState(() {
                    _result = 'SUCCESS: Email verified for ${result.email}';
                  });
                } catch (e) {
                  setState(() {
                    _result = 'ERROR: $e';
                  });
                }
              },
              child: const Text('Test Email OTP'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                try {
                  // Send phone OTP
                  await _authService.sendPhoneOtp(phoneNumber: '+1234567890');
                  
                  // Now try to verify with the entered OTP
                  final result = await _authService.verifyPhone(
                    otp: _otpController.text,
                  );
                  
                  setState(() {
                    _result = 'SUCCESS: Phone verified for ${result.phoneNumber}';
                  });
                } catch (e) {
                  setState(() {
                    _result = 'ERROR: $e';
                  });
                }
              },
              child: const Text('Test Phone OTP'),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _result.isEmpty ? 'No test run yet' : _result,
                style: TextStyle(
                  color: _result.startsWith('SUCCESS') ? Colors.green : Colors.red,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }
}
