import 'package:flutter/material.dart';
import 'screens/sutta_list_screen.dart';

void main() => runApp(const TripitakaApp());

class TripitakaApp extends StatelessWidget {
  const TripitakaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'එන්න ත්‍රිපිටකය අහන්න ',
      theme: ThemeData(
        primarySwatch: Colors.amber,
      ),
      home: const SuttaListScreen(),
    );
  }
}
