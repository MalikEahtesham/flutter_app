import 'package:flutter/material.dart';

class MyRecordsScreen extends StatelessWidget {
  const MyRecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Center(
          child: Text('My Record Screen', style: TextStyle(fontSize: 24)),
        ),
      ),
    );
  }
}
