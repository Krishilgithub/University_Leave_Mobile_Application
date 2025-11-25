import 'package:flutter/material.dart';
import 'student_area.dart';
import 'faculty_area.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('University Leave Manager'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Student'),
              Tab(text: 'Faculty'),
            ],
          ),
        ),
        body: TabBarView(children: [StudentArea(), FacultyArea()]),
      ),
    );
  }
}
