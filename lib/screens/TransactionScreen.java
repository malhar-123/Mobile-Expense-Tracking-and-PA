import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';

class TransactionScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionProvider>(context);
    final transactions = provider.transactions;

    return Scaffold(
      appBar: AppBar(title: const Text('WHAT DID YOU BUY NOW!!')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Income: \$${provider.totalIncome.toStringAsFixed(2)}  |  '
              'Expense: \$${provider.totalExpense.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: transactions.length,
              itemBuilder: (_, i) {
                final t = transactions[i];
                return ListTile(
                  leading: Icon(
                    t.isExpense ? Icons.arrow_downward : Icons.arrow_upward,
                    color: t.isExpense ? Colors.red : Colors.green,
                  ),
                  title: Text(t.title),
                  subtitle: Text('${t.category} | ${t.date.toLocal()}'),
                  trailing: Text(
                    (t.isExpense ? '-' : '+') +
                        '\$${t.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: t.isExpense ? Colors.red : Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTransactionDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddTransactionDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    String category = 'General';
    bool isExpense = true;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Transaction'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Amount'),
              ),
              DropdownButton<String>(
                value: category,
                onChanged: (v) => setState(() => category = v!),
                items: ['General', 'Food', 'Rent', 'Travel', 'Shopping']
                    .map((c) =>
                        DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
              ),
              // ✅ Replaced SwitchListTile with a dropdown selector
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Type'),
                  DropdownButton<bool>(
                    value: isExpense,
                    items: const [
                      DropdownMenuItem(
                          value: true, child: Text('Expense')),
                      DropdownMenuItem(
                          value: false, child: Text('Income')),
                    ],
                    onChanged: (v) => setState(() => isExpense = v!),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (titleCtrl.text.isNotEmpty &&
                    amountCtrl.text.isNotEmpty) {
                  Provider.of<TransactionProvider>(context, listen: false)
                      .addTransaction(
                    titleCtrl.text,
                    double.parse(amountCtrl.text),
                    category,
                    isExpense,
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
