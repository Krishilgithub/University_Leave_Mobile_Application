import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../models/leave_application.dart';
import '../models/leave_balance.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  static List<LeaveApplication> _inMemoryData = [];
  DatabaseHelper._init();

  Future<Database?> get database async {
    if (kIsWeb) {
      // For web, we use in-memory storage with SharedPreferences backup
      return null;
    }
    if (_database != null) return _database;
    _database = await _initDB();
    return _database;
  }

  Future<Database> _initDB() async {
    if (kIsWeb) throw Exception('SQLite not supported on web');

    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = p.join(documentsDirectory.path, 'leave_applications.db');

    return await openDatabase(
      path,
      version: 2, // Updated version for new schema
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE leaves(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            enrollment TEXT NOT NULL,
            fromDate TEXT NOT NULL,
            toDate TEXT NOT NULL,
            reason TEXT NOT NULL,
            documentPath TEXT,
            status TEXT DEFAULT 'Pending',
            createdAt TEXT DEFAULT CURRENT_TIMESTAMP,
            leaveType TEXT DEFAULT 'Casual',
            dayCount INTEGER
          )
        ''');

        await db.execute('''
          CREATE TABLE leave_balances(
            enrollment TEXT PRIMARY KEY,
            casualLeave INTEGER DEFAULT 12,
            medicalLeave INTEGER DEFAULT 10,
            emergencyLeave INTEGER DEFAULT 5,
            personalLeave INTEGER DEFAULT 3,
            totalUsed INTEGER DEFAULT 0,
            casualUsed INTEGER DEFAULT 0,
            medicalUsed INTEGER DEFAULT 0,
            emergencyUsed INTEGER DEFAULT 0,
            personalUsed INTEGER DEFAULT 0
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Add new columns to existing leaves table
          await db.execute(
              'ALTER TABLE leaves ADD COLUMN leaveType TEXT DEFAULT "Casual"');
          await db.execute('ALTER TABLE leaves ADD COLUMN dayCount INTEGER');

          // Create leave_balances table
          await db.execute('''
            CREATE TABLE leave_balances(
              enrollment TEXT PRIMARY KEY,
              casualLeave INTEGER DEFAULT 12,
              medicalLeave INTEGER DEFAULT 10,
              emergencyLeave INTEGER DEFAULT 5,
              personalLeave INTEGER DEFAULT 3,
              totalUsed INTEGER DEFAULT 0,
              casualUsed INTEGER DEFAULT 0,
              medicalUsed INTEGER DEFAULT 0,
              emergencyUsed INTEGER DEFAULT 0,
              personalUsed INTEGER DEFAULT 0
            )
          ''');
        }
      },
    );
  }

  Future<void> initDB() async {
    if (kIsWeb) {
      // For web, load data from SharedPreferences
      await _loadFromSharedPreferences();
    } else {
      // For mobile, initialize SQLite database
      await database;
    }
  }

  // Web-specific methods using SharedPreferences
  Future<void> _loadFromSharedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final String? dataJson = prefs.getString('leave_applications');
    if (dataJson != null) {
      final List<dynamic> dataList = json.decode(dataJson);
      _inMemoryData =
          dataList.map((item) => LeaveApplication.fromMap(item)).toList();
    }
  }

  Future<void> _saveToSharedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final String dataJson = json.encode(
      _inMemoryData.map((item) => item.toMap()).toList(),
    );
    await prefs.setString('leave_applications', dataJson);
  }

  Future<int> insertLeave(LeaveApplication leave) async {
    // Calculate day count if not provided
    leave.dayCount ??= leave.leaveDays;

    if (kIsWeb) {
      // Web implementation using in-memory storage
      final id = _inMemoryData.isNotEmpty
          ? _inMemoryData
                  .map((e) => e.id ?? 0)
                  .reduce((a, b) => a > b ? a : b) +
              1
          : 1;
      leave.id = id;
      leave.createdAt = DateTime.now().toIso8601String();
      _inMemoryData.add(leave);
      await _saveToSharedPreferences();

      // Update leave balance if approved
      if (leave.status == 'Approved') {
        await _updateLeaveBalance(
            leave.enrollment, leave.leaveType, leave.leaveDays);
      }

      return id;
    } else {
      // Mobile implementation using SQLite
      final db = await database;
      leave.createdAt = DateTime.now().toIso8601String();
      final result = await db!.insert('leaves', leave.toMap());

      // Update leave balance if approved
      if (leave.status == 'Approved') {
        await _updateLeaveBalance(
            leave.enrollment, leave.leaveType, leave.leaveDays);
      }

      return result;
    }
  }

  Future<List<LeaveApplication>> fetchLeaves({
    String? enrollment,
    String? statusFilter,
  }) async {
    if (kIsWeb) {
      // Web implementation using in-memory storage
      List<LeaveApplication> result = List.from(_inMemoryData);

      if (enrollment != null && enrollment.isNotEmpty) {
        result =
            result.where((leave) => leave.enrollment == enrollment).toList();
      }

      if (statusFilter != null && statusFilter != 'All') {
        result = result.where((leave) => leave.status == statusFilter).toList();
      }

      // Sort by fromDate descending
      result.sort((a, b) => b.fromDate.compareTo(a.fromDate));
      return result;
    } else {
      // Mobile implementation using SQLite
      final db = await database;
      String where = '';
      List<dynamic> args = [];

      if (enrollment != null && enrollment.isNotEmpty) {
        where += 'enrollment = ?';
        args.add(enrollment);
      }

      if (statusFilter != null && statusFilter != 'All') {
        if (where.isNotEmpty) where += ' AND ';
        where += 'status = ?';
        args.add(statusFilter);
      }

      final maps = await db!.query(
        'leaves',
        where: where.isEmpty ? null : where,
        whereArgs: args.isEmpty ? null : args,
        orderBy: 'fromDate DESC',
      );
      return maps.map((m) => LeaveApplication.fromMap(m)).toList();
    }
  }

  Future<List<LeaveApplication>> fetchAllPending() async {
    if (kIsWeb) {
      // Web implementation
      return _inMemoryData.where((leave) => leave.status == 'Pending').toList()
        ..sort((a, b) => b.fromDate.compareTo(a.fromDate));
    } else {
      // Mobile implementation using SQLite
      final db = await database;
      final maps = await db!.query(
        'leaves',
        where: 'status = ?',
        whereArgs: ['Pending'],
        orderBy: 'fromDate DESC',
      );
      return maps.map((m) => LeaveApplication.fromMap(m)).toList();
    }
  }

  Future<int> updateStatus(int id, String status) async {
    if (kIsWeb) {
      // Web implementation
      final index = _inMemoryData.indexWhere((leave) => leave.id == id);
      if (index != -1) {
        _inMemoryData[index].status = status;
        await _saveToSharedPreferences();
        return 1;
      }
      return 0;
    } else {
      // Mobile implementation using SQLite
      final db = await database;
      return await db!.update(
        'leaves',
        {'status': status},
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  }

  Future<int> countApproved(String enrollment) async {
    if (kIsWeb) {
      // Web implementation
      return _inMemoryData
          .where(
            (leave) =>
                leave.enrollment == enrollment && leave.status == 'Approved',
          )
          .length;
    } else {
      // Mobile implementation using SQLite
      final db = await database;
      final result = await db!.rawQuery(
        'SELECT COUNT(*) FROM leaves WHERE enrollment = ? AND status = ?',
        [enrollment, 'Approved'],
      );
      return result.first['COUNT(*)'] as int? ?? 0;
    }
  }

  // Leave Balance Management
  Future<LeaveBalance> getLeaveBalance(String enrollment) async {
    if (kIsWeb) {
      // Web implementation - load from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final balanceJson = prefs.getString('leave_balance_$enrollment');

      LeaveBalance balance;
      if (balanceJson != null) {
        balance = LeaveBalance.fromMap(json.decode(balanceJson));
      } else {
        balance = LeaveBalance(enrollment: enrollment);
      }

      // Calculate used leave from applications
      await _calculateUsedLeave(balance);
      return balance;
    } else {
      // Mobile implementation using SQLite
      final db = await database;
      final result = await db!.query(
        'leave_balances',
        where: 'enrollment = ?',
        whereArgs: [enrollment],
      );

      LeaveBalance balance;
      if (result.isNotEmpty) {
        balance = LeaveBalance.fromMap(result.first);
      } else {
        balance = LeaveBalance(enrollment: enrollment);
        await _saveLeaveBalance(balance);
      }

      // Calculate used leave from applications
      await _calculateUsedLeave(balance);
      return balance;
    }
  }

  Future<void> _saveLeaveBalance(LeaveBalance balance) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          'leave_balance_${balance.enrollment}', json.encode(balance.toMap()));
    } else {
      final db = await database;
      await db!.insert(
        'leave_balances',
        balance.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<void> _updateLeaveBalance(
      String enrollment, String leaveType, int days) async {
    final balance = await getLeaveBalance(enrollment);
    balance.updateUsedLeave(leaveType, days);
    await _saveLeaveBalance(balance);
  }

  Future<void> _calculateUsedLeave(LeaveBalance balance) async {
    final approvedLeaves = await fetchLeaves(
      enrollment: balance.enrollment,
      statusFilter: 'Approved',
    );

    // Reset counters
    balance.casualUsed = 0;
    balance.medicalUsed = 0;
    balance.emergencyUsed = 0;
    balance.personalUsed = 0;

    // Calculate used leave by type
    for (final leave in approvedLeaves) {
      balance.updateUsedLeave(leave.leaveType, leave.leaveDays);
    }
  }
}
