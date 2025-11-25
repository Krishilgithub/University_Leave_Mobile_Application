class LeaveApplication {
  int? id;
  String name;
  String enrollment;
  String fromDate; // stored as ISO yyyy-MM-dd
  String toDate;
  String reason;
  String? documentPath; // local file path
  String status; // Pending / Approved / Rejected
  String? createdAt; // timestamp when leave was created
  String leaveType; // Casual / Medical / Emergency / Personal
  int? dayCount; // number of leave days

  LeaveApplication({
    this.id,
    required this.name,
    required this.enrollment,
    required this.fromDate,
    required this.toDate,
    required this.reason,
    this.documentPath,
    this.status = 'Pending',
    this.createdAt,
    this.leaveType = 'Casual',
    this.dayCount,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'enrollment': enrollment,
      'fromDate': fromDate,
      'toDate': toDate,
      'reason': reason,
      'documentPath': documentPath,
      'status': status,
      'createdAt': createdAt,
      'leaveType': leaveType,
      'dayCount': dayCount,
    };
  }

  factory LeaveApplication.fromMap(Map<String, dynamic> map) {
    return LeaveApplication(
      id: map['id'],
      name: map['name'],
      enrollment: map['enrollment'],
      fromDate: map['fromDate'],
      toDate: map['toDate'],
      reason: map['reason'],
      documentPath: map['documentPath'],
      status: map['status'],
      createdAt: map['createdAt'],
      leaveType: map['leaveType'] ?? 'Casual',
      dayCount: map['dayCount'],
    );
  }

  // Calculate number of days between fromDate and toDate
  int get leaveDays {
    if (dayCount != null) return dayCount!;

    try {
      final from = DateTime.parse(fromDate);
      final to = DateTime.parse(toDate);
      return to.difference(from).inDays +
          1; // +1 to include both start and end dates
    } catch (e) {
      return 1; // fallback
    }
  }
}
