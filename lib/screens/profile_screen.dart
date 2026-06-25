import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trip_expense_sharing/utils/app_colors.dart';
import '../providers/auth_provider.dart';
import '../providers/group_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final groupProvider = Provider.of<GroupProvider>(context);
    final user = authProvider.user;

    // કાયમી લાઇટ થીમ માટે કલર્સ
    const textColor = AppColors.darkGrey;
    const subTextColor = AppColors.textGrey;
    final dividerColor = Colors.grey[300]!;

    // ડેટા ગણતરી (વ્યક્તિગત ખર્ચ અને લેવાના પૈસા)
    final double totalSpent = user != null ? groupProvider.getUserTotalSpent(user.uid) : 0.0;
    final double totalToReceive = user != null ? groupProvider.getUserTotalToReceive(user.uid) : 0.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Profile Settings',
          style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold)
        ),
        iconTheme: const IconThemeData(color: AppColors.primaryGreen),
      ),
      body: user == null
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGreen))
          : SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  // Header Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: AppColors.primaryGreen.withOpacity(0.8),
                          child: Text(
                            user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                            style: const TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name,
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                user.email,
                                style: const TextStyle(fontSize: 14, color: subTextColor),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Spent અને To Receive બોક્સ
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildStatBox(
                            label: 'Total Spent',
                            amount: totalSpent,
                            color: Colors.orange.shade700,
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: _buildStatBox(
                            label: 'To Receive',
                            amount: totalToReceive,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                  Divider(indent: 20, endIndent: 20, color: dividerColor),

                  // Menu Items List
                  _buildMenuItem(
                    icon: Icons.edit_outlined,
                    title: 'Edit Profile',
                    onTap: () => _showEditProfileDialog(context, authProvider, user.name),
                  ),
                  _buildMenuItem(
                    icon: Icons.group_outlined,
                    title: 'My Groups',
                    onTap: () {
                      Navigator.pop(context);
                    },
                  ),

                  _buildMenuItem(
                    icon: Icons.info_outline_rounded,
                    title: 'Help: Usage Guide',
                    onTap: () => _showHelpSummary(context),
                  ),

                  _buildMenuItem(
                    icon: Icons.logout_rounded,
                    title: 'Logout',
                    textColor: Colors.red,
                    iconColor: Colors.red,
                    onTap: () {
                      // Show confirmation dialog
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            title: const Text('Logout',style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold),),
                            content: const Text('Are you sure you want to log out?'),
                            actions: [
                              // Cancel Button
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(), // Closes the dialog
                                child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                              ),
                              // Confirm Button
                              TextButton(
                                onPressed: () async {
                                  Navigator.of(context).pop(); // Closes the dialog
                                  await authProvider.logout(); // Executes logout logic
                                  if (context.mounted) {
                                    //Navigates back to the first route (usually Login/Welcome screen)
                                    Navigator.of(context).popUntil((route) => route.isFirst);
                                  }
                                },
                                child: const Text('Logout', style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }

  // Stat Box Widget
  Widget _buildStatBox({required String label, required double amount, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
          const SizedBox(height: 8),
          FittedBox(
            child: Text(
              '₹${amount.toStringAsFixed(0)}',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context, AuthProvider auth, String currentName) {
    final nameController = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Edit Profile',
          style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: nameController,
          decoration: InputDecoration(
            labelText: 'Name',
            labelStyle: const TextStyle(color: Colors.grey),
            filled: true,
            fillColor: const Color(0xFFEBEBE2),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen),
            onPressed: () async {
              if (nameController.text.trim().isNotEmpty) {
                await auth.updateProfileName(nameController.text.trim());
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated!'), backgroundColor: Colors.green));
                }
              }
            },
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showHelpSummary(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.help_center, color: AppColors.primaryGreen),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Usage Guide',
                style: TextStyle(color: Colors.black),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('How to use BillBuddy?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              SizedBox(height: 15),
              Text('• Dashboard: Create groups for trips.'),
              Text('• Members: Add friends using email.'),
              Text('• Expenses: Add payment details.'),
              Text('• Settlement: See who owes whom.'),
              SizedBox(height: 15),
              Text('Happy Splitting! 🚀', style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
    Color? iconColor,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
      leading: Icon(icon, color: iconColor ?? AppColors.darkGrey, size: 26),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: textColor ?? AppColors.darkGrey,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
    );
  }
}
