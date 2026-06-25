import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/group.dart';
import '../models/expense.dart';
import '../models/app_user.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // User Operations
  Future<void> updateUserName(String uid, String newName) async {
    await _firestore.collection('users').doc(uid).update({'name': newName});
  }

  // Group Operations
  Future<String> createGroup(Group group) async {
    DocumentReference docRef = await _firestore.collection('groups').add(group.toMap());
    await docRef.update({'groupId': docRef.id});
    
    await _firestore.collection('group_members').add({
      'groupId': docRef.id,
      'userId': group.createdBy,
      'joinedAt': DateTime.now(),
    });
    
    return docRef.id;
  }

  Future<void> updateGroup(String groupId, String name, String destination) async {
    await _firestore.collection('groups').doc(groupId).update({
      'groupName': name,
      'destination': destination,
    });
  }

  Future<void> deleteGroup(String groupId) async {
    // Delete group document
    await _firestore.collection('groups').doc(groupId).delete();
    
    // Delete members mapping
    var members = await _firestore.collection('group_members').where('groupId', isEqualTo: groupId).get();
    for (var doc in members.docs) {
      await doc.reference.delete();
    }

    // Delete expenses
    var expenses = await _firestore.collection('expenses').where('groupId', isEqualTo: groupId).get();
    for (var doc in expenses.docs) {
      await doc.reference.delete();
    }
  }

  Stream<List<Group>> getGroupsForUser(String userId) {
    return _firestore
        .collection('group_members')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .asyncMap((snapshot) async {
      List<Group> groups = [];
      for (var doc in snapshot.docs) {
        String groupId = doc['groupId'];
        DocumentSnapshot groupDoc = await _firestore.collection('groups').doc(groupId).get();
        if (groupDoc.exists) {
          Map<String, dynamic> data = groupDoc.data() as Map<String, dynamic>;
          data['groupId'] = groupDoc.id;
          groups.add(Group.fromMap(data));
        }
      }
      return groups;
    });
  }

  // Member Operations
  Future<void> addMemberToGroup(String groupId, String email) async {
    QuerySnapshot userSnap = await _firestore.collection('users').where('email', isEqualTo: email).limit(1).get();
    if (userSnap.docs.isNotEmpty) {
      String userId = userSnap.docs.first.id;
      QuerySnapshot memberSnap = await _firestore
          .collection('group_members')
          .where('groupId', isEqualTo: groupId)
          .where('userId', isEqualTo: userId)
          .get();
      
      if (memberSnap.docs.isEmpty) {
        await _firestore.collection('group_members').add({
          'groupId': groupId,
          'userId': userId,
          'joinedAt': DateTime.now(),
        });
      } else {
        throw Exception('User already in group');
      }
    } else {
      throw Exception('User not found');
    }
  }

  Stream<List<AppUser>> getGroupMembers(String groupId) {
    return _firestore
        .collection('group_members')
        .where('groupId', isEqualTo: groupId)
        .snapshots()
        .asyncMap((snapshot) async {
      List<AppUser> members = [];
      for (var doc in snapshot.docs) {
        String userId = doc['userId'];
        DocumentSnapshot userDoc = await _firestore.collection('users').doc(userId).get();
        if (userDoc.exists) {
          members.add(AppUser.fromMap(userDoc.data() as Map<String, dynamic>));
        }
      }
      return members;
    });
  }

  // Expense Operations
  Future<void> addExpense(Expense expense) async {
    DocumentReference docRef = await _firestore.collection('expenses').add(expense.toMap());
    await docRef.update({'expenseId': docRef.id});
  }

  Future<void> deleteExpense(String expenseId) async {
    await _firestore.collection('expenses').doc(expenseId).delete();
  }

  Stream<List<Expense>> getExpenses(String groupId) {
    return _firestore
        .collection('expenses')
        .where('groupId', isEqualTo: groupId)
        .snapshots()
        .map((snapshot) {
          final expenses = snapshot.docs.map((doc) {
            Map<String, dynamic> data = doc.data();
            data['expenseId'] = doc.id;
            return Expense.fromMap(data);
          }).toList();
          expenses.sort((a, b) => b.expenseDate.compareTo(a.expenseDate));
          return expenses;
        });
  }
}
