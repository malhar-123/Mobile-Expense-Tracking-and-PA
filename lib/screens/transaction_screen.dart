import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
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
          // --- SUMMARY ---
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Income: \$${provider.totalIncome.toStringAsFixed(2)}  |  '
                  'Expense: \$${provider.totalExpense.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),

          // --- PIE CHART ---
          if (transactions.isNotEmpty)
            SizedBox(
              height: 200,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: PieChart(
                  PieChartData(
                    sections: _generatePieSections(provider),
                    sectionsSpace: 2,
                    centerSpaceRadius: 40,
                    borderData: FlBorderData(show: false),
                  ),
                ),
              ),
            ),

          const SizedBox(height: 20),

          // --- LINE CHART: INCOME VS EXPENSE ---
          if (transactions.isNotEmpty)
            SizedBox(
              height: 220,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: LineChart(_generateLineChart(provider)),
              ),
            )
          else
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('No data to visualize yet!',
                  style: TextStyle(fontSize: 14, color: Colors.grey)),
            ),

          const Divider(),

          // --- TRANSACTION LIST ---
          Expanded(
            child: transactions.isEmpty
                ? const Center(child: Text('No transactions yet!'))
                : ListView.builder(
              itemCount: transactions.length,
              itemBuilder: (_, i) {
                final t = transactions[i];
                return Dismissible(
                  key: Key(t.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.redAccent,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) {
                    Provider.of<TransactionProvider>(context,
                        listen: false)
                        .deleteTransaction(t.id);
                  },
                  child: ListTile(
                    leading: Icon(
                      t.isExpense
                          ? Icons.arrow_downward
                          : Icons.arrow_upward,
                      color:
                      t.isExpense ? Colors.redAccent : Colors.green,
                    ),
                    title: Text(t.title),
                    subtitle:
                    Text('${t.category} | ${t.date.toLocal()}'),
                    trailing: Text(
                      (t.isExpense ? '-' : '+') +
                          '\$${t.amount.toStringAsFixed(2)}',
                      style: TextStyle(
                        color:
                        t.isExpense ? Colors.redAccent : Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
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

  // --- PIE CHART DATA ---
  List<PieChartSectionData> _generatePieSections(
      TransactionProvider provider) {
    final Map<String, double> categoryTotals = {};
    for (var t in provider.transactions.where((t) => t.isExpense)) {
      categoryTotals[t.category] =
          (categoryTotals[t.category] ?? 0) + t.amount;
    }

    final total = categoryTotals.values.fold(0.0, (sum, e) => sum + e);
    if (total == 0) return [];

    return categoryTotals.entries.map((entry) {
      final percentage = (entry.value / total) * 100;
      return PieChartSectionData(
        title: '${entry.key}\n${percentage.toStringAsFixed(1)}%',
        color: _getCategoryColor(entry.key),
        value: entry.value,
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 12,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      );
    }).toList();
  }

  // --- LINE CHART DATA ---
  LineChartData _generateLineChart(TransactionProvider provider) {
    // Group transactions by day (for simplicity)
    final Map<String, double> dailyIncome = {};
    final Map<String, double> dailyExpense = {};

    for (var t in provider.transactions) {
      final day = "${t.date.month}/${t.date.day}";
      if (t.isExpense) {
        dailyExpense[day] = (dailyExpense[day] ?? 0) + t.amount;
      } else {
        dailyIncome[day] = (dailyIncome[day] ?? 0) + t.amount;
      }
    }

    final sortedDays = [
      ...dailyIncome.keys,
      ...dailyExpense.keys,
    ].toSet().toList()
      ..sort((a, b) {
        final aParts = a.split('/');
        final bParts = b.split('/');
        final aVal = int.parse(aParts[0]) * 31 + int.parse(aParts[1]);
        final bVal = int.parse(bParts[0]) * 31 + int.parse(bParts[1]);
        return aVal.compareTo(bVal);
      });

    final List<FlSpot> incomePoints = [];
    final List<FlSpot> expensePoints = [];

    for (int i = 0; i < sortedDays.length; i++) {
      final day = sortedDays[i];
      incomePoints.add(FlSpot(i.toDouble(), dailyIncome[day] ?? 0));
      expensePoints.add(FlSpot(i.toDouble(), dailyExpense[day] ?? 0));
    }

    return LineChartData(
      gridData: FlGridData(show: true, horizontalInterval: 50),
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (val, _) {
              if (val.toInt() < sortedDays.length) {
                return Text(sortedDays[val.toInt()],
                    style: const TextStyle(fontSize: 10));
              }
              return const Text('');
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 50,
            getTitlesWidget: (val, _) =>
                Text('\$${val.toInt()}', style: const TextStyle(fontSize: 10)),
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: incomePoints,
          isCurved: true,
          color: Colors.green,
          barWidth: 3,
          belowBarData: BarAreaData(
            show: true,
            color: Colors.green.withOpacity(0.2),
          ),
        ),
        LineChartBarData(
          spots: expensePoints,
          isCurved: true,
          color: Colors.redAccent,
          barWidth: 3,
          belowBarData: BarAreaData(
            show: true,
            color: Colors.redAccent.withOpacity(0.2),
          ),
        ),
      ],
    );
  }

  // --- COLOR PER CATEGORY ---
  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Food':
        return Colors.orange;
      case 'Rent':
        return Colors.redAccent;
      case 'Travel':
        return Colors.blueAccent;
      case 'Shopping':
        return Colors.purple;
      default:
        return Colors.teal;
    }
  }

  // --- ADD TRANSACTION DIALOG ---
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
