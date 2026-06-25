import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trip_expense_sharing/screens/group_summary_screen.dart';
import 'package:trip_expense_sharing/utils/app_colors.dart';
import '../providers/group_provider.dart';
import '../models/app_user.dart';
import 'add_expense_screen.dart';
import 'package:intl/intl.dart';

class GroupDetailsScreen extends StatefulWidget {
  final String groupId;
  final String groupName;

  const GroupDetailsScreen({super.key, required this.groupId, required this.groupName});

  @override
  State<GroupDetailsScreen> createState() => _GroupDetailsScreenState();
}

class _GroupDetailsScreenState extends State<GroupDetailsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<GroupProvider>(context, listen: false).fetchGroupDetails(widget.groupId);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groupProvider = Provider.of<GroupProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(widget.groupName, 
          style: const TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold)
        ),
        iconTheme: const IconThemeData(color: AppColors.primaryGreen),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryGreen,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primaryGreen,
          indicatorWeight: 3,
          dividerColor: Colors.transparent,
          tabs: const [
            Tab(text: 'Expenses'),
            Tab(text: 'Members'),
            Tab(text: 'Settlement'),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: IconButton(
              icon: const Icon(
                Icons.collections_bookmark_sharp,
                size: 35,
                color: AppColors.primaryGreen,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => GroupSummaryScreen(
                      groupId: widget.groupId,
                      groupName: widget.groupName,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: groupProvider.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGreen))
          : TabBarView(
              controller: _tabController,
              children: [
                _buildExpensesTab(groupProvider),
                _buildMembersTab(groupProvider),
                _buildSettlementTab(groupProvider),
              ],
            ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.primaryGreen,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AddExpenseScreen(groupId: widget.groupId)),
                );
              },
              label: const Text('Add Expense', style: TextStyle(color: Colors.white)),
              icon: const Icon(Icons.add, color: Colors.white),
            )
          : _tabController.index == 1 
            ? FloatingActionButton.extended(
                backgroundColor: AppColors.primaryGreen,
                onPressed: () => _showAddMemberDialog(context),
                label: const Text('Add Member', style: TextStyle(color: Colors.white)),
                icon: const Icon(Icons.person_add, color: Colors.white),
              )
            : null,
    );
  }

  Widget _buildExpensesTab(GroupProvider provider) {
    if (provider.expenses.isEmpty) {
      return const Center(child: Text('No expenses recorded yet.', style: TextStyle(color: Colors.grey)));
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: provider.expenses.length,
      itemBuilder: (context, index) {
        final expense = provider.expenses[index];
        final payer = provider.members.firstWhere(
          (m) => m.uid == expense.paidBy, 
          orElse: () => AppUser(uid: '', name: 'Unknown', email: '', phone: '', profileImage: '', createdAt: DateTime.now())
        );

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: BorderSide(color: Colors.grey.withOpacity(0.1)),
          ),
          child: ListTile(

            title: Text(expense.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('Paid by: ${payer.name} • ${DateFormat('dd MMM').format(expense.expenseDate)}', 
                style: TextStyle(color: Colors.grey[600], fontSize: 13)),
            ),
            trailing: Text(
              '₹${expense.amount.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: AppColors.primaryGreen),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMembersTab(GroupProvider provider) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: provider.members.length,
      itemBuilder: (context, index) {
        final member = provider.members[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: BorderSide(color: Colors.grey.withOpacity(0.1)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: const Color(0xFFEBEBE2),
              child: Icon(Icons.person, color: AppColors.primaryGreen, size: 22),
            ),
            title: Text(member.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(member.email, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSettlementTab(GroupProvider provider) {
    if (provider.members.isEmpty) {
      return const Center(child: Text('Add members to see settlements.'));
    }

    if (provider.expenses.isEmpty) {
      return const Center(child: Text('No expenses yet.', style: TextStyle(color: Colors.grey)));
    }

    Map<String, double> memberTotalPaid = {};
    for (var member in provider.members) {
      memberTotalPaid[member.uid] = 0.0;
    }
    for (var expense in provider.expenses) {
      memberTotalPaid[expense.paidBy] = (memberTotalPaid[expense.paidBy] ?? 0.0) + expense.amount;
    }

    final settlements = provider.settlements;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Total Paid by Each', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.darkGrey)),
          const SizedBox(height: 12),
          ...provider.members.map((member) {
            double paid = memberTotalPaid[member.uid] ?? 0.0;
            return Card(
              elevation: 0,
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: ListTile(
                leading: const CircleAvatar(backgroundColor: Color(0xFFEBEBE2), child: Icon(Icons.person, color: AppColors.primaryGreen, size: 20)),
                title: Text(member.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                trailing: Text('₹${paid.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryGreen, fontSize: 16)),
              ),
            );
          }).toList(),
          const SizedBox(height: 24),
          const Text('Who owes Whom', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.darkGrey)),
          const SizedBox(height: 12),
          if (settlements.isEmpty)
            const Center(child: Padding(
              padding: EdgeInsets.all(20.0),
              child: Text('All settled up! 🎉', style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold, fontSize: 16)),
            ))
          else
            ...settlements.map((settlement) {
              // orElse માં Fallback યુઝર આપ્યો છે જેથી 'first' એરર ના આવે
              final fallbackUser = AppUser(uid: '', name: 'User', email: '', phone: '', profileImage: '', createdAt: DateTime.now());
              final fromMember = provider.members.firstWhere((m) => m.uid == settlement.fromUser, orElse: () => fallbackUser);
              final toMember = provider.members.firstWhere((m) => m.uid == settlement.toUser, orElse: () => fallbackUser);

              return Card(
                elevation: 0,
                color: const Color(0xFFFFF3E0),
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  leading: const Icon(Icons.sync_alt, color: Colors.orange),
                  title: RichText(
                    text: TextSpan(
                      style: const TextStyle(color: Colors.black, fontSize: 15),
                      children: [
                        TextSpan(text: fromMember.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        const TextSpan(text: ' owes '),
                        TextSpan(text: toMember.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  trailing: Text(
                    '₹${settlement.amount.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red, fontSize: 16),
                  ),
                ),
              );
            }).toList(),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food': return Icons.restaurant;
      case 'travel': return Icons.flight;
      case 'hotel': return Icons.hotel;
      case 'fuel': return Icons.local_gas_station;
      case 'shopping': return Icons.shopping_bag;
      default: return Icons.receipt_long;
    }
  }

  void _showAddMemberDialog(BuildContext context) {
    final emailController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Add Member',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryGreen),
              ),
              const SizedBox(height: 25),
              TextFormField(
                controller: emailController,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.email_outlined, color: AppColors.primaryGreen),
                  hintText: 'Member Email Address',
                  filled: true,
                  fillColor: const Color(0xFFEBEBE2),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                  onPressed: () async {
                    if (emailController.text.isNotEmpty) {
                      try {
                        await Provider.of<GroupProvider>(context, listen: false)
                            .addMember(widget.groupId, emailController.text.trim());
                        if (context.mounted) Navigator.pop(context);
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
                      }
                    }
                  },
                  child: const Text('Add Member', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              Center(child: TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.grey)))),
            ],
          ),
        ),
      ),
    );
  }
}
