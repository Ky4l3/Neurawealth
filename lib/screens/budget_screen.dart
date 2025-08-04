import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/financial_service.dart';
import '../models/user_profile.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final TextEditingController _spendingController = TextEditingController();
  String? _selectedCategoryId;

  @override
  void dispose() {
    _spendingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Budget Overview'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Consumer<FinancialService>(
        builder: (context, financial, child) {
          final profile = financial.userProfile;
          
          if (profile == null) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildMonthlyOverview(profile),
                const SizedBox(height: 24),
                _buildFinancialGoals(profile),
                const SizedBox(height: 24),
                _buildBillsSection(profile),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMonthlyOverview(UserProfile profile) {
    final monthlyBalance = profile.monthlyIncome - profile.monthlyExpenses;
    final savingsRate = profile.monthlyIncome > 0 
        ? (monthlyBalance / profile.monthlyIncome) * 100 
        : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Monthly Overview',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildOverviewItem(
                    'Income',
                    '\$${profile.monthlyIncome.toStringAsFixed(0)}',
                    Colors.green,
                    Icons.attach_money,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildOverviewItem(
                    'Expenses',
                    '\$${profile.monthlyExpenses.toStringAsFixed(0)}',
                    Colors.red,
                    Icons.money_off,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildOverviewItem(
                    'Balance',
                    '\$${monthlyBalance.toStringAsFixed(0)}',
                    monthlyBalance >= 0 ? Colors.green : Colors.red,
                    Icons.account_balance_wallet,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildOverviewItem(
                    'Savings Rate',
                    '${savingsRate.toStringAsFixed(1)}%',
                    savingsRate >= 20 ? Colors.green : Colors.orange,
                    Icons.savings,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewItem(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
      children: [
          Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: color,
                  fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialGoals(UserProfile profile) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
                  'Financial Goals',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
                IconButton(
                  onPressed: () {
                    // TODO: Add new goal
                  },
                  icon: const Icon(Icons.add),
            ),
          ],
        ),
        const SizedBox(height: 16),
            if (profile.goals.isEmpty)
              const Center(
                child: Text(
                  'No financial goals set yet',
                  style: TextStyle(color: Colors.grey),
                ),
              )
            else
              Column(
                children: profile.goals.map((goal) {
                  final progress = goal.targetAmount > 0 
                      ? (goal.currentAmount / goal.targetAmount) * 100 
                      : 0.0;
                  
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                                goal.name,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${progress.toStringAsFixed(1)}%',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: progress >= 100 ? Colors.green : Colors.orange,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            goal.description,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                  const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
                                '\$${goal.currentAmount.toStringAsFixed(0)} / \$${goal.targetAmount.toStringAsFixed(0)}',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
                                goal.category,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey[500],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
                            value: progress / 100,
          backgroundColor: Colors.grey[300],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              progress >= 100 ? Colors.green : Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBillsSection(UserProfile profile) {
    final upcomingBills = profile.bills.where((bill) => 
        bill.dueDate.isAfter(DateTime.now()) && !bill.isPaid).toList();
    final overdueBills = profile.bills.where((bill) => 
        bill.dueDate.isBefore(DateTime.now()) && !bill.isPaid).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
                  'Bills & Payments',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
                ),
                IconButton(
                  onPressed: () {
                    // TODO: Add new bill
                  },
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (overdueBills.isNotEmpty) ...[
              Text(
                'Overdue',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ...overdueBills.map((bill) => _buildBillItem(bill, true)),
                    const SizedBox(height: 16),
            ],
            if (upcomingBills.isNotEmpty) ...[
              Text(
                'Upcoming',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ...upcomingBills.map((bill) => _buildBillItem(bill, false)),
            ],
            if (profile.bills.isEmpty)
              const Center(
                child: Text(
                  'No bills added yet',
                  style: TextStyle(color: Colors.grey),
                ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBillItem(Bill bill, bool isOverdue) {
    final daysUntilDue = bill.dueDate.difference(DateTime.now()).inDays;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isOverdue ? Colors.red[50] : Colors.green[50],
      child: ListTile(
        leading: Icon(
          Icons.receipt,
          color: isOverdue ? Colors.red : Colors.green,
        ),
        title: Text(
          bill.name,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isOverdue ? Colors.red[700] : Colors.green[700],
          ),
        ),
        subtitle: Text(
          isOverdue 
              ? 'Overdue by ${daysUntilDue.abs()} days'
              : 'Due in $daysUntilDue days',
          style: TextStyle(
            color: isOverdue ? Colors.red[600] : Colors.green[600],
          ),
        ),
        trailing: Text(
          '\$${bill.amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isOverdue ? Colors.red[700] : Colors.green[700],
          ),
        ),
      ),
    );
  }
} 