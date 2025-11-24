import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // launches the main flutter app
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      //title of the app
      title: 'Food Planner',

      //removes the debug banner in the top-right
      debugShowCheckedModeBanner: false,

      //sets the main theme for the app
      theme: ThemeData(
        primarySwatch: Colors.deepOrange, // main color theme
      ),

      //first screen the user sees when the app launches
      home: const HomeScreen(),
    );
  }
}
