import '../models/expense.dart';
import '../models/settlement.dart';
import '../models/app_user.dart';

class SettlementService {
  static List<Settlement> calculateSettlements(List<Expense> expenses, List<AppUser> members) {
    Map<String, double> balances = {};

    // Initialize balances for all members
    for (var member in members) {
      balances[member.uid] = 0.0;
    }

    // Calculate balance for each member
    for (var expense in expenses) {
      double amountPerPerson = expense.amount / expense.splitBetween.length;
      
      // The person who paid gets a credit
      balances[expense.paidBy] = (balances[expense.paidBy] ?? 0.0) + expense.amount;
      
      // Everyone included in the split gets a debit
      for (var uid in expense.splitBetween) {
        balances[uid] = (balances[uid] ?? 0.0) - amountPerPerson;
      }
    }

    List<Settlement> settlements = [];
    
    // Separate into debtors and creditors
    List<MapEntry<String, double>> debtors = [];
    List<MapEntry<String, double>> creditors = [];

    balances.forEach((uid, balance) {
      if (balance < -0.01) {
        debtors.add(MapEntry(uid, balance.abs()));
      } else if (balance > 0.01) {
        creditors.add(MapEntry(uid, balance));
      }
    });

    // Greedily match debtors and creditors
    int i = 0;
    int j = 0;
    while (i < debtors.length && j < creditors.length) {
      double amount = debtors[i].value < creditors[j].value ? debtors[i].value : creditors[j].value;
      
      settlements.add(Settlement(
        fromUser: debtors[i].key,
        toUser: creditors[j].key,
        amount: amount,
      ));

      debtors[i] = MapEntry(debtors[i].key, debtors[i].value - amount);
      creditors[j] = MapEntry(creditors[j].key, creditors[j].value - amount);

      if (debtors[i].value < 0.01) i++;
      if (creditors[j].value < 0.01) j++;
    }

    return settlements;
  }
}
