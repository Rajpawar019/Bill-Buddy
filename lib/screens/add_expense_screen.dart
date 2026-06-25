import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trip_expense_sharing/utils/app_colors.dart';
import '../models/expense.dart';
import '../providers/group_provider.dart';
import 'package:intl/intl.dart';

class AddExpenseScreen extends StatefulWidget {
  final String groupId;

  const AddExpenseScreen({super.key, required this.groupId});

  @override
  _AddExpenseScreenState createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  String _selectedCategory = 'Food';
  String? _paidBy;
  List<String> _splitBetween = [];
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  final List<String> _categories = ['Food', 'Hotel', 'Travel', 'Fuel', 'Shopping', 'Other'];

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<GroupProvider>(context, listen: false);
    if (provider.members.isNotEmpty) {
      _paidBy = provider.members.first.uid;
      _splitBetween = provider.members.map((m) => m.uid).toList();
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final groupProvider = Provider.of<GroupProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Add Expense', 
          style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold)
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryGreen),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Expense Information',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.darkGrey),
              ),
              const SizedBox(height: 25),
              
              _buildTextField(
                controller: _titleController,
                hintText: 'Expense Title',
                icon: Icons.title,
                validator: (value) => value != null && value.isNotEmpty ? null : 'Enter title',
              ),
              const SizedBox(height: 16),

              _buildTextField(
                controller: _amountController,
                hintText: 'Amount',
                icon: Icons.currency_rupee,
                keyboardType: TextInputType.number,
                validator: (value) => value != null && double.tryParse(value) != null ? null : 'Enter valid amount',
              ),
              const SizedBox(height: 16),

              // Date Picker Button (Like Create Group)
              _buildDateButton(
                label: DateFormat('dd/MM/yyyy').format(_selectedDate),
                onPressed: () => _selectDate(context),
              ),

              const SizedBox(height: 24),
              const Text(
                'Category & Payment',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.darkGrey),
              ),
              const SizedBox(height: 15),

              _buildDropdownField<String>(
                value: _selectedCategory,
                items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) => setState(() => _selectedCategory = val!),
                label: 'Category',
                icon: Icons.category_outlined,
              ),
              const SizedBox(height: 16),

              _buildDropdownField<String>(
                value: _paidBy,
                items: groupProvider.members.map((m) => DropdownMenuItem(value: m.uid, child: Text(m.name))).toList(),
                onChanged: (val) => setState(() => _paidBy = val),
                label: 'Paid By',
                icon: Icons.person_outline,
              ),
              
              const SizedBox(height: 24),
              const Text(
                'Split Between',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.darkGrey),
              ),
              const SizedBox(height: 10),
              
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFEBEBE2),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: groupProvider.members.map((member) {
                    bool isSelected = _splitBetween.contains(member.uid);
                    return CheckboxListTile(
                      title: Text(member.name),
                      activeColor: AppColors.primaryGreen,
                      value: isSelected,
                      onChanged: (val) {
                        setState(() {
                          if (val == true) {
                            _splitBetween.add(member.uid);
                          } else {
                            _splitBetween.remove(member.uid);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ),
              
              const SizedBox(height: 40),

              ElevatedButton(
                onPressed: _isSaving
                    ? null
                    : () async {
                        if (_formKey.currentState!.validate() && _paidBy != null && _splitBetween.isNotEmpty) {
                          setState(() => _isSaving = true);
                          try {
                            final expense = Expense(
                              expenseId: '',
                              groupId: widget.groupId,
                              title: _titleController.text.trim(),
                              category: _selectedCategory,
                              amount: double.parse(_amountController.text.trim()),
                              paidBy: _paidBy!,
                              splitBetween: _splitBetween,
                              description: '',
                              expenseDate: _selectedDate,
                              createdAt: DateTime.now(),
                            );
                            await groupProvider.addExpense(expense);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Expense saved!'), backgroundColor: Colors.green),
                              );
                              Navigator.pop(context);
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                              );
                            }
                          } finally {
                            if (mounted) setState(() => _isSaving = false);
                          }
                        } else if (_splitBetween.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Select at least one person'), backgroundColor: Colors.orange),
                          );
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  elevation: 0,
                ),
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Save Expense', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: AppColors.primaryGreen, size: 22),
        hintText: hintText,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 15),
        filled: true,
        fillColor: const Color(0xFFEBEBE2),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      ),
      validator: validator,
    );
  }

  Widget _buildDropdownField<T>({
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required Function(T?) onChanged,
    required String label,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFEBEBE2),
        borderRadius: BorderRadius.circular(15),
      ),
      child: DropdownButtonFormField<T>(
        value: value,
        items: items,
        onChanged: onChanged,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: AppColors.primaryGreen, size: 22),
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildDateButton({required String label, required VoidCallback onPressed}) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFEBEBE2),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, size: 20, color: AppColors.primaryGreen),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(fontSize: 15, color: Colors.black87)),
          ],
        ),
      ),
    );
  }
}
