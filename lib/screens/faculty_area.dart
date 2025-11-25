import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/leave_application.dart';
import '../services/database_helper.dart';

class FacultyArea extends StatelessWidget {
  const FacultyArea({super.key});

  @override
  Widget build(BuildContext context) {
    return Navigator(
      onGenerateRoute: (settings) =>
          MaterialPageRoute(builder: (_) => FacultyHome()),
    );
  }
}

class FacultyHome extends StatefulWidget {
  const FacultyHome({super.key});

  @override
  _FacultyHomeState createState() => _FacultyHomeState();
}

class _FacultyHomeState extends State<FacultyHome> {
  final DateFormat fmt = DateFormat('yyyy-MM-dd');

  Future<List<LeaveApplication>> loadPending() async =>
      await DatabaseHelper.instance.fetchAllPending();

  void _decide(LeaveApplication l, String status) async {
    await DatabaseHelper.instance.updateStatus(l.id!, status);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Marked ${l.enrollment} as $status')),
    );
  }

  Color statusColor(String status) {
    switch (status) {
      case 'Approved':
        return Colors.green;
      case 'Rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Faculty Review')),
      body: FutureBuilder<List<LeaveApplication>>(
        future: loadPending(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final pending = snapshot.data!;
          if (pending.isEmpty) {
            return const Center(child: Text('No pending applications'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: pending.length,
            itemBuilder: (context, i) {
              final l = pending[i];
              return Card(
                child: ListTile(
                  title: Text('${l.name} — ${l.enrollment}'),
                  subtitle: Text(
                    '${l.fromDate} → ${l.toDate}\n${l.reason}\nDoc: ${l.documentPath == null ? 'None' : l.documentPath!.split('/').last.split('\\').last}',
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.check, color: Colors.green),
                        onPressed: () => _decide(l, 'Approved'),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.red),
                        onPressed: () => _decide(l, 'Rejected'),
                      ),
                    ],
                  ),
                  onTap: () {
                    if (l.documentPath != null) {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Document'),
                          content: Text('Path: ${l.documentPath}'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Close'),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
