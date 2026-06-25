import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:trip_expense_sharing/utils/app_colors.dart';
import '../providers/group_provider.dart';

class GroupSummaryScreen extends StatelessWidget {
  final String groupId;
  final String groupName;

  const GroupSummaryScreen({
    super.key, 
    required this.groupId, 
    required this.groupName
  });

  @override
  Widget build(BuildContext context) {
    final groupProvider = Provider.of<GroupProvider>(context);
    final totalExpenses = groupProvider.totalExpense;
    final memberCount = groupProvider.members.length;
    final perPersonExpense = memberCount > 0 ? totalExpenses / memberCount : 0.0;
    
    final categoryData = _calculateCategoryData(groupProvider.expenses);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.primaryGreen, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Group Summary',
          style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Text(
              groupName,
              style: const TextStyle(fontSize: 18, color: AppColors.darkGrey, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 30),
            
            // Main Summary Card - BillBuddy Styled
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
                // border: Border.all(color: AppColors.primaryGreen.withOpacity(0.1)),
                border: Border.all(
                  color: AppColors.primaryGreen,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 25),
                  const Text('Total Expenses', style: TextStyle(color: Colors.grey, fontSize: 15)),
                  const SizedBox(height: 8),
                  Text(
                    '₹${totalExpenses.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: AppColors.primaryGreen),
                  ),
                  const SizedBox(height: 25),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEBEBE2), // BillBuddy secondary background
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(25),),
                      // border: Border.all(
                      //   color: AppColors.primaryGreen,
                      //   width: 2,
                      // ),
                    ),
                    child: Column(
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Per Person Expense', style: TextStyle(color: Colors.grey, fontSize: 14)),
                            Icon(Icons.keyboard_arrow_down, size: 18, color: Colors.grey),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '₹${perPersonExpense.toStringAsFixed(0)}',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.darkGrey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 40),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Expense by Category',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.darkGrey),
              ),
            ),
            const SizedBox(height: 25),
            
            // Pie Chart and Legend
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: SizedBox(
                    height: 180,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                        sections: _buildChartSections(categoryData, totalExpenses),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: categoryData.isEmpty 
                      ? [const Text('No expenses', style: TextStyle(color: Colors.grey))]
                      : categoryData.entries.map((entry) {
                          final percentage = totalExpenses > 0 ? (entry.value / totalExpenses) * 100 : 0.0;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: _getCategoryColor(entry.key),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    entry.key,
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.darkGrey),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  '${percentage.toStringAsFixed(0)}%',
                                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Map<String, double> _calculateCategoryData(List expenses) {
    Map<String, double> data = {};
    for (var expense in expenses) {
      data[expense.category] = (data[expense.category] ?? 0.0) + expense.amount;
    }
    return data;
  }

  List<PieChartSectionData> _buildChartSections(Map<String, double> data, double total) {
    if (total == 0) {
      return [
        PieChartSectionData(color: Colors.grey[200]!, value: 1, title: '', radius: 50)
      ];
    }
    return data.entries.map((entry) {
      return PieChartSectionData(
        color: _getCategoryColor(entry.key),
        value: entry.value,
        title: '',
        radius: 50,
      );
    }).toList();
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'hotel': return const Color(0xFF2196F3);
      case 'food': return AppColors.primaryGreen;
      case 'travel': return const Color(0xFFFFA000);
      case 'fuel': return const Color(0xFFF44336);
      case 'shopping': return const Color(0xFF9C27B0);
      default: return Colors.blueGrey.shade300;
    }
  }
}
