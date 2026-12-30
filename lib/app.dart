import 'package:flutter/material.dart';

import 'ui/screens/home_screen.dart';

const appTitle = 'Мой музыкальный плеер';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: appTitle,
      home: HomeScreen(title: appTitle),
    );
  }
}