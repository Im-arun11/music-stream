import 'package:flutter/material.dart';

void main() {
  runApp(const MusicApp());
}

class MusicApp extends StatelessWidget {
  const MusicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('My Music App'),
        ),
        body: const Center(
          child: Text(
            'Hello Music 🎵',
            style: TextStyle(fontSize: 24),
          ),
        ),
      ),
    );
  }
}