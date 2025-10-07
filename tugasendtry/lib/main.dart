import 'package:flutter/material.dart';
import 'tugas.dart'; // Import file baru Anda

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Data Mahasiswa & Dosen',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const TugasPage(), // Panggil TugasPage
    );
  }
}