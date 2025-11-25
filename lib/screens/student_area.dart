import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import '../models/leave_application.dart';
import '../services/database_helper.dart';
import 'leave_status_screen.dart';

class StudentArea extends StatefulWidget {
  const StudentArea({super.key});

  @override
  _StudentAreaState createState() => _StudentAreaState();
}

class _StudentAreaState extends State<StudentArea> {
  String enrollmentFilter = '';

  @override
  Widget build(BuildContext context) {
    return Navigator(
      onGenerateRoute: (settings) {
        Widget page;
        if (settings.name == '/status') {
          page = LeaveStatusScreen(enrollment: enrollmentFilter);
        } else {
          page = StudentHome(
            onEnrollmentChanged: (val) {
              setState(() {
                enrollmentFilter = val;
              });
            },
          );
        }
        return MaterialPageRoute(builder: (_) => page);
      },
    );
  }
}

class StudentHome extends StatefulWidget {
  final ValueChanged<String> onEnrollmentChanged;
  const StudentHome({super.key, required this.onEnrollmentChanged});
  @override
  _StudentHomeState createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _enrollController = TextEditingController();
  DateTime? fromDate;
  DateTime? toDate;
  final _reasonController = TextEditingController();
  String? docPath;
  String selectedLeaveType = 'Casual';
  final DateFormat fmt = DateFormat('yyyy-MM-dd');

  Future<void> pickDocument() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.any);
    if (result != null) {
      if (kIsWeb) {
        // For web, we can't save files to local file system
        // Instead, store the file name for display purposes
        setState(() {
          docPath = result.files.single.name;
        });
      } else {
        // For mobile platforms, you could save the file
        // For simplicity, just store the original path
        setState(() {
          docPath = result.files.single.path ?? result.files.single.name;
        });
      }
    }
  }

  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (fromDate == null || toDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please pick from and to dates')));
      return;
    }
    final leave = LeaveApplication(
      name: _nameController.text.trim(),
      enrollment: _enrollController.text.trim(),
      fromDate: fmt.format(fromDate!),
      toDate: fmt.format(toDate!),
      reason: _reasonController.text.trim(),
      documentPath: docPath,
      status: 'Pending',
      leaveType: selectedLeaveType,
    );
    await DatabaseHelper.instance.insertLeave(leave);
    widget.onEnrollmentChanged(_enrollController.text.trim());
    _nameController.clear();
    _reasonController.clear();
    setState(() {
      fromDate = null;
      toDate = null;
      docPath = null;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Leave applied successfully')));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                TextFormField(
                  controller: _enrollController,
                  decoration: const InputDecoration(labelText: 'Enrollment Number'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) setState(() => fromDate = picked);
                        },
                        child: Text(
                          fromDate == null
                              ? 'Pick From Date'
                              : 'From: ${fmt.format(fromDate!)}',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: fromDate ?? DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) setState(() => toDate = picked);
                        },
                        child: Text(
                          toDate == null
                              ? 'Pick To Date'
                              : 'To: ${fmt.format(toDate!)}',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Leave Type Dropdown
                DropdownButtonFormField<String>(
                  value: selectedLeaveType,
                  decoration: const InputDecoration(
                    labelText: 'Leave Type',
                    border: OutlineInputBorder(),
                  ),
                  items: ['Casual', 'Medical', 'Emergency', 'Personal']
                      .map((type) => DropdownMenuItem(
                            value: type,
                            child: Text(type),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedLeaveType = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _reasonController,
                  decoration: const InputDecoration(labelText: 'Reason'),
                  maxLines: 3,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: pickDocument,
                      icon: const Icon(Icons.attach_file),
                      label: const Text('Upload Document'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        docPath == null
                            ? 'No document chosen'
                            : docPath!.split('/').last.split('\\').last,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: submit,
                        child: const Text('Apply'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          String enrollment = _enrollController.text.trim();
                          if (enrollment.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Please enter enrollment number first'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }
                          // Navigate directly with the enrollment
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  LeaveStatusScreen(enrollment: enrollment),
                            ),
                          );
                        },
                        child: const Text('View Status'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Show quick leave balance if enrollment entered
          FutureBuilder<int>(
            future: _enrollController.text.trim().isEmpty
                ? Future.value(0)
                : DatabaseHelper.instance.countApproved(
                    _enrollController.text.trim(),
                  ),
            builder: (context, snapshot) {
              final used = snapshot.data ?? 0;
              const total = 10; // quota
              final remaining = total - used;
              return Card(
                child: ListTile(
                  title: const Text('Leave Balance'),
                  subtitle: Text(
                    'You have $remaining leaves left (used: $used of $total)',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
