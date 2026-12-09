import 'package:flutter/material.dart';
import 'routagenamed/screens/Homepage.dart';
import 'routagenamed/screens/first_screen.dart';
import 'routagenamed/screens/second_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Named Routes Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      initialRoute: '/home',
      routes: {
        '/home': (context) => const HomePage(),
        '/details': (context) => const FirstScreen(),
        '/contact': (context) => const SecondScreen(),
      },

    );
  }
}