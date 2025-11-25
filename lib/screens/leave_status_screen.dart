import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/leave_application.dart';
import '../models/leave_balance.dart';
import '../services/database_helper.dart';

class LeaveStatusScreen extends StatefulWidget {
  final String enrollment;
  const LeaveStatusScreen({super.key, required this.enrollment});
  @override
  _LeaveStatusScreenState createState() => _LeaveStatusScreenState();
}

class _LeaveStatusScreenState extends State<LeaveStatusScreen> {
  String selectedFilter = 'All';
  final DateFormat fmt = DateFormat('yyyy-MM-dd');
  LeaveBalance? currentBalance;

  @override
  void initState() {
    super.initState();
    _loadLeaveBalance();
  }

  Future<void> _loadLeaveBalance() async {
    if (widget.enrollment.trim().isNotEmpty) {
      final balance =
          await DatabaseHelper.instance.getLeaveBalance(widget.enrollment);
      setState(() {
        currentBalance = balance;
      });
    }
  }

  Future<List<LeaveApplication>> loadLeaves() async {
    if (widget.enrollment.trim().isEmpty) {
      print('DEBUG: Enrollment is empty, returning empty list');
      return [];
    }
    print('DEBUG: Loading leaves for enrollment: ${widget.enrollment}');
    final result = await DatabaseHelper.instance.fetchLeaves(
      enrollment: widget.enrollment,
      statusFilter: selectedFilter == 'All' ? null : selectedFilter,
    );
    print('DEBUG: Found ${result.length} leaves');
    return result;
  }

  bool isOngoing(LeaveApplication l) {
    final today = DateTime.now();
    final from = DateTime.parse(l.fromDate);
    final to = DateTime.parse(l.toDate);
    return (today.isAtSameMomentAs(from) ||
        today.isAtSameMomentAs(to) ||
        (today.isAfter(from) && today.isBefore(to)));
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

  Color leaveTypeColor(String leaveType) {
    switch (leaveType.toLowerCase()) {
      case 'casual':
        return Colors.green[400]!;
      case 'medical':
        return Colors.blue[400]!;
      case 'emergency':
        return Colors.red[400]!;
      case 'personal':
        return Colors.purple[400]!;
      default:
        return Colors.grey[400]!;
    }
  }

  Color leaveTypeBackgroundColor(String leaveType) {
    switch (leaveType.toLowerCase()) {
      case 'casual':
        return Colors.green[50]!;
      case 'medical':
        return Colors.blue[50]!;
      case 'emergency':
        return Colors.red[50]!;
      case 'personal':
        return Colors.purple[50]!;
      default:
        return Colors.grey[50]!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Leave Applications'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Filter and stats section
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Column(
              children: [
                // Leave Balance Card
                if (currentBalance != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.blue[400]!, Colors.blue[600]!],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Leave Balance',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildBalanceItem(
                                'Casual',
                                currentBalance!.casualRemaining,
                                currentBalance!.casualLeave,
                                Colors.green[300]!),
                            _buildBalanceItem(
                                'Medical',
                                currentBalance!.medicalRemaining,
                                currentBalance!.medicalLeave,
                                Colors.blue[300]!),
                            _buildBalanceItem(
                                'Emergency',
                                currentBalance!.emergencyRemaining,
                                currentBalance!.emergencyLeave,
                                Colors.red[300]!),
                            _buildBalanceItem(
                                'Personal',
                                currentBalance!.personalRemaining,
                                currentBalance!.personalLeave,
                                Colors.purple[300]!),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.info_outline,
                                  color: Colors.white, size: 16),
                              const SizedBox(width: 8),
                              Text(
                                'Total Remaining: ${currentBalance!.remainingLeave} days',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Enrollment: ${widget.enrollment}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.indigo[50],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedFilter,
                          items: ['All', 'Pending', 'Approved', 'Rejected']
                              .map((s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(s),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => selectedFilter = v);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Quick stats
                FutureBuilder<List<LeaveApplication>>(
                  future: DatabaseHelper.instance
                      .fetchLeaves(enrollment: widget.enrollment),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const SizedBox();
                    final allLeaves = snapshot.data!;
                    final pending =
                        allLeaves.where((l) => l.status == 'Pending').length;
                    final approved =
                        allLeaves.where((l) => l.status == 'Approved').length;
                    final rejected =
                        allLeaves.where((l) => l.status == 'Rejected').length;

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatCard('Total', allLeaves.length, Colors.blue),
                        _buildStatCard('Pending', pending, Colors.orange),
                        _buildStatCard('Approved', approved, Colors.green),
                        _buildStatCard('Rejected', rejected, Colors.red),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          // Leave applications list
          Expanded(
            child: FutureBuilder<List<LeaveApplication>>(
              future: loadLeaves(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.event_busy,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No leave applications found',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Submit your first leave application!',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final leaves = snapshot.data!;
                return RefreshIndicator(
                  onRefresh: () async {
                    setState(() {});
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: leaves.length,
                    itemBuilder: (context, i) {
                      final l = leaves[i];
                      final ongoing = isOngoing(l);
                      return _buildLeaveCard(l, ongoing);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaveCard(LeaveApplication leave, bool isOngoing) {
    final typeColor = leaveTypeColor(leave.leaveType);
    final backgroundColor =
        isOngoing ? Colors.blue[50] : leaveTypeBackgroundColor(leave.leaveType);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isOngoing ? 4 : 2,
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isOngoing
            ? const BorderSide(color: Colors.blue, width: 2)
            : BorderSide(color: typeColor.withOpacity(0.3), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with leave type badge, dates and status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Leave type badge
                      Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: typeColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          leave.leaveType.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${leave.fromDate} → ${leave.toDate}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${leave.leaveDays} day${leave.leaveDays > 1 ? 's' : ''}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor(leave.status),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    leave.status.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Ongoing indicator
            if (isOngoing)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  '🟢 ONGOING',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            if (isOngoing) const SizedBox(height: 12),

            // Reason
            Text(
              'Reason: ${leave.reason}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),

            // Details row
            Row(
              children: [
                Icon(Icons.person, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  leave.name,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(width: 16),
                Icon(Icons.attach_file, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    leave.documentPath == null
                        ? 'No document'
                        : leave.documentPath!.split('/').last.split('\\').last,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            // Created at
            if (leave.createdAt != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    'Applied: ${_formatDateTime(leave.createdAt!)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceItem(String type, int remaining, int total, Color color) {
    final percentage = total > 0 ? remaining / total : 0.0;
    return Column(
      children: [
        Text(
          '$remaining/$total',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 40,
          height: 6,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(3),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: percentage,
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          type,
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  String _formatDateTime(String dateTimeStr) {
    try {
      final dateTime = DateTime.parse(dateTimeStr);
      return DateFormat('MMM dd, yyyy - hh:mm a').format(dateTime);
    } catch (e) {
      return dateTimeStr;
    }
  }
}
