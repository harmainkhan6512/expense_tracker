import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'add_expense.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> expenses = [];
  double totalExpenses = 0;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchExpenses();
  }


  Future<void> fetchExpenses() async {
    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Please login first');
      }

      final data = await supabase
          .from('expenses')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      double total = 0;

      for (var expense in data) {
        total += (expense['amount'] as num).toDouble();
      }

      if (!mounted) return;

      setState(() {
        expenses = data;
        totalExpenses = total;
      });
    } catch (e) {
      showError(e);
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  Future<void> saveExpense({
    Map<String, dynamic>? expense,
  }) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => AddExpense(expense: expense),
      ),
    );

    if (!mounted || result == null) return;

    try {
      if (expense == null) {
        await supabase.from('expenses').insert(result);
      } else {
        await supabase
            .from('expenses')
            .update(result)
            .eq('id', expense['id']);
      }

      await fetchExpenses();
    } catch (e) {
      showError(e);
    }
  }


  Future<void> deleteExpense(String id) async {
    try {
      await supabase
          .from('expenses')
          .delete()
          .eq('id', id);

      await fetchExpenses();
    } catch (e) {
      showError(e);
    }
  }


  Future<void> logout() async {
    try {
      await supabase.auth.signOut();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
            (route) => false,
      );
    } catch (e) {
      showError(e);
    }
  }


  void showError(Object error) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error.toString()),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        centerTitle: true,

        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),

      body: Column(
        children: [


          Container(
            height: 130,
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            alignment: Alignment.center,

            decoration: BoxDecoration(
              color: Colors.teal,
              borderRadius: BorderRadius.circular(15),
            ),

            child: Text(
              'Total Expenses\nRs. ${totalExpenses.toStringAsFixed(2)}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),


          Expanded(
            child: loading
                ? const Center(
              child: CircularProgressIndicator(),
            )
                : expenses.isEmpty
                ? const Center(
              child: Text(
                'No expenses yet',
                style: TextStyle(fontSize: 18),
              ),
            )
                : ListView.builder(
              itemCount: expenses.length,
              itemBuilder: (context, index) {
                final expense = expenses[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 5,
                  ),

                  child: ListTile(
                    leading: const Icon(
                      Icons.wallet,
                      color: Colors.teal,
                    ),

                    title: Text(
                      expense['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    subtitle: Text(
                      "${expense['category']} - Rs. ${expense['amount']}",
                    ),


                    onTap: () {
                      saveExpense(expense: expense);
                    },


                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                      ),
                      onPressed: () {
                        deleteExpense(expense['id']);
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        onPressed: () {
          saveExpense();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}