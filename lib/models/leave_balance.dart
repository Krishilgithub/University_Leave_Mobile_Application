class LeaveBalance {
  String enrollment;
  int casualLeave;
  int medicalLeave;
  int emergencyLeave;
  int personalLeave;
  int totalAllowed;
  int totalUsed;

  LeaveBalance({
    required this.enrollment,
    this.casualLeave = 12, // Default annual casual leave
    this.medicalLeave = 10, // Default annual medical leave
    this.emergencyLeave = 5, // Default annual emergency leave
    this.personalLeave = 3, // Default annual personal leave
    this.totalUsed = 0,
  }) : totalAllowed =
            30; // Total annual leave (casual + medical + emergency + personal)

  int get remainingLeave => totalAllowed - totalUsed;
  int get casualRemaining => casualLeave - getCasualUsed();
  int get medicalRemaining => medicalLeave - getMedicalUsed();
  int get emergencyRemaining => emergencyLeave - getEmergencyUsed();
  int get personalRemaining => personalLeave - getPersonalUsed();

  // These will be calculated from leave applications
  int casualUsed = 0;
  int medicalUsed = 0;
  int emergencyUsed = 0;
  int personalUsed = 0;

  int getCasualUsed() => casualUsed;
  int getMedicalUsed() => medicalUsed;
  int getEmergencyUsed() => emergencyUsed;
  int getPersonalUsed() => personalUsed;

  Map<String, dynamic> toMap() {
    return {
      'enrollment': enrollment,
      'casualLeave': casualLeave,
      'medicalLeave': medicalLeave,
      'emergencyLeave': emergencyLeave,
      'personalLeave': personalLeave,
      'totalUsed': totalUsed,
      'casualUsed': casualUsed,
      'medicalUsed': medicalUsed,
      'emergencyUsed': emergencyUsed,
      'personalUsed': personalUsed,
    };
  }

  factory LeaveBalance.fromMap(Map<String, dynamic> map) {
    return LeaveBalance(
      enrollment: map['enrollment'],
      casualLeave: map['casualLeave'] ?? 12,
      medicalLeave: map['medicalLeave'] ?? 10,
      emergencyLeave: map['emergencyLeave'] ?? 5,
      personalLeave: map['personalLeave'] ?? 3,
      totalUsed: map['totalUsed'] ?? 0,
    )
      ..casualUsed = map['casualUsed'] ?? 0
      ..medicalUsed = map['medicalUsed'] ?? 0
      ..emergencyUsed = map['emergencyUsed'] ?? 0
      ..personalUsed = map['personalUsed'] ?? 0;
  }

  void updateUsedLeave(String leaveType, int days) {
    switch (leaveType.toLowerCase()) {
      case 'casual':
        casualUsed += days;
        break;
      case 'medical':
        medicalUsed += days;
        break;
      case 'emergency':
        emergencyUsed += days;
        break;
      case 'personal':
        personalUsed += days;
        break;
    }
    totalUsed = casualUsed + medicalUsed + emergencyUsed + personalUsed;
  }
}
