import 'package:flutter/material.dart';

class AddExpense extends StatefulWidget {
  final Map<String, dynamic>? expense;

  const AddExpense({super.key, this.expense});

  @override
  State<AddExpense> createState() => _AddExpenseState();
}

class _AddExpenseState extends State<AddExpense> {
  final nameController = TextEditingController();
  final amountController = TextEditingController();

  String? selectedCategory;

  @override
  void initState() {
    super.initState();

    if (widget.expense != null) {
      nameController.text = widget.expense!['name'];
      amountController.text =
          widget.expense!['amount'].toString();
      selectedCategory = widget.expense!['category'];
    }
  }

  // Save Expense
  void saveExpense() {
    String name = nameController.text.trim();
    double? amount = double.tryParse(amountController.text);

    if (name.isEmpty ||
        amount == null ||
        !amount.isFinite ||
        amount <= 0 ||
        selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid expense details'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.pop(context, {
      'name': name,
      'amount': amount,
      'category': selectedCategory,
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.expense == null
              ? 'Add Expense'
              : 'Edit Expense',
        ),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 30),

          const Icon(
            Icons.account_balance_wallet,
            size: 80,
            color: Colors.teal,
          ),

          const SizedBox(height: 30),

          // Expense Name
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Expense Name',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.edit),
            ),
          ),

          const SizedBox(height: 20),

          // Amount
          TextField(
            controller: amountController,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            decoration: const InputDecoration(
              labelText: 'Amount',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.payments),
            ),
          ),

          const SizedBox(height: 20),

          // Category
          DropdownButtonFormField<String>(
            initialValue: selectedCategory,
            decoration: const InputDecoration(
              labelText: 'Category',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.category),
            ),

            items: [
              'Food',
              'Travel',
              'Shopping',
              'Education',
              'Bills',
              'Other',
            ].map((item) {
              return DropdownMenuItem(
                value: item,
                child: Text(item),
              );
            }).toList(),

            onChanged: (value) {
              selectedCategory = value;
            },
          ),

          const SizedBox(height: 25),

          // Save and Update Button
          SizedBox(
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
              ),
              onPressed: saveExpense,
              child: Text(
                widget.expense == null
                    ? 'Save Expense'
                    : 'Update Expense',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}