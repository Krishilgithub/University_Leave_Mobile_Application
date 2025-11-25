import 'package:flutter/material.dart';
import 'services/database_helper.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.initDB();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'University Leave Manager',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
