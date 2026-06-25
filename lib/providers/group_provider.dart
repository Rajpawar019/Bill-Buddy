import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/group.dart';
import '../models/expense.dart';
import '../models/app_user.dart';
import '../services/database_service.dart';
import '../services/settlement_service.dart';
import '../models/settlement.dart';

class GroupProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  List<Group> _groups = [];
  List<AppUser> _members = [];
  List<Expense> _expenses = [];
  bool _isLoading = false;

  double _globalTotalSpent = 0.0;
  double _globalTotalToReceive = 0.0;

  List<Group> get groups => _groups;
  List<AppUser> get members => _members;
  List<Expense> get expenses => _expenses;
  bool get isLoading => _isLoading;
  double get globalTotalSpent => _globalTotalSpent;
  double get globalTotalToReceive => _globalTotalToReceive;

  double getUserTotalSpent(String userId) => _globalTotalSpent;
  double getUserTotalToReceive(String userId) => _globalTotalToReceive;

  void fetchGroups(String userId) {
    _dbService.getGroupsForUser(userId).listen((groups) {
      _groups = groups;
      _calculateGlobalStats(userId);
      notifyListeners();
    });
  }

  void fetchGroupDetails(String groupId) {
    _isLoading = true;
    notifyListeners();

    _dbService.getGroupMembers(groupId).listen((members) {
      _members = members;
      notifyListeners();
    });

    _dbService.getExpenses(groupId).listen((expenses) {
      _expenses = expenses;
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> _calculateGlobalStats(String userId) async {
    double spent = 0;
    double toReceive = 0;

    try {
      for (var group in _groups) {
        final expenseSnap = await FirebaseFirestore.instance
            .collection('expenses')
            .where('groupId', isEqualTo: group.groupId)
            .get();
        final groupExpenses = expenseSnap.docs.map((doc) => Expense.fromMap(doc.data())).toList();

        final memberSnap = await FirebaseFirestore.instance
            .collection('group_members')
            .where('groupId', isEqualTo: group.groupId)
            .get();
        
        List<AppUser> groupMembers = [];
        for (var doc in memberSnap.docs) {
          final userDoc = await FirebaseFirestore.instance.collection('users').doc(doc['userId']).get();
          if (userDoc.exists) {
            groupMembers.add(AppUser.fromMap(userDoc.data()!));
          }
        }

        spent += groupExpenses.where((e) => e.paidBy == userId).fold(0.0, (sum, e) => sum + e.amount);
        final groupSettlements = SettlementService.calculateSettlements(groupExpenses, groupMembers);
        toReceive += groupSettlements.where((s) => s.toUser == userId).fold(0.0, (sum, s) => sum + s.amount);
      }

      _globalTotalSpent = spent;
      _globalTotalToReceive = toReceive;
      notifyListeners();
    } catch (e) {
      debugPrint("Error calculating stats: $e");
    }
  }

  Future<void> createGroup(Group group) async { 
    await _dbService.createGroup(group); 
    notifyListeners();
  }

  Future<void> updateGroup(String groupId, String name, String destination) async {
    await _dbService.updateGroup(groupId, name, destination);
    notifyListeners();
  }

  Future<void> deleteGroup(String groupId) async {
    await _dbService.deleteGroup(groupId);
    notifyListeners();
  }

  Future<void> addMember(String groupId, String email) async { 
    await _dbService.addMemberToGroup(groupId, email); 
    notifyListeners();
  }

  Future<void> addExpense(Expense expense) async { 
    await _dbService.addExpense(expense); 
    notifyListeners();
  }
  
  Future<void> deleteExpense(String expenseId) async {
    await _dbService.deleteExpense(expenseId);
    notifyListeners();
  }

  List<Settlement> get settlements => SettlementService.calculateSettlements(_expenses, _members);
  double get totalExpense => _expenses.fold(0.0, (sum, item) => sum + item.amount);
}
