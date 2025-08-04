import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/financial_service.dart';
import '../auth_service.dart';
import '../models/user_profile.dart';

class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key});

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool _isRecurring = false;

  final List<String> _categories = [
    'Utilities',
    'Rent/Mortgage',
    'Insurance',
    'Subscriptions',
    'Phone/Internet',
    'Transportation',
    'Entertainment',
    'Other',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Bills & Subscriptions'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddBillDialog(),
          ),
        ],
      ),
      body: Consumer<FinancialService>(
        builder: (context, financial, child) {
          final profile = financial.userProfile;
          if (profile == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSummaryCards(profile),
                const SizedBox(height: 24),
                _buildBillsList(profile),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCards(UserProfile profile) {
    final totalBills = profile.bills.fold<double>(
      0, (sum, bill) => sum + bill.amount);
    final overdueBills = profile.bills.where((bill) => 
      bill.dueDate.isBefore(DateTime.now()) && !bill.isPaid
    ).toList();
    final upcomingBills = profile.bills.where((bill) {
      final now = DateTime.now();
      final weekFromNow = now.add(const Duration(days: 7));
      return bill.dueDate.isAfter(now) && 
             bill.dueDate.isBefore(weekFromNow) &&
             !bill.isPaid;
    }).toList();
    final paidBills = profile.bills.where((bill) => bill.isPaid).toList();

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                'Total Bills',
                '\$${totalBills.toStringAsFixed(2)}',
                Icons.receipt,
                Colors.blue[600]!,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                'Overdue',
                '${overdueBills.length}',
                Icons.warning,
                Colors.red[600]!,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                'Upcoming',
                '${upcomingBills.length}',
                Icons.schedule,
                Colors.orange[600]!,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                'Paid',
                '${paidBills.length}',
                Icons.check_circle,
                Colors.green[600]!,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBillsList(UserProfile profile) {
    final sortedBills = List<Bill>.from(profile.bills)
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'All Bills',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        if (sortedBills.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(
                    Icons.receipt_outlined,
                    size: 48,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No bills yet',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add your first bill to start tracking',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[500],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        else
          ...sortedBills.map((bill) => _buildBillCard(bill)),
      ],
    );
  }

  Widget _buildBillCard(Bill bill) {
    final isOverdue = bill.dueDate.isBefore(DateTime.now()) && !bill.isPaid;
    final daysUntilDue = bill.dueDate.difference(DateTime.now()).inDays;

    Color statusColor;
    String statusText;
    
    if (isOverdue) {
      statusColor = Colors.red[600]!;
      statusText = 'Overdue';
    } else if (daysUntilDue <= 3) {
      statusColor = Colors.orange[600]!;
      statusText = 'Due soon';
    } else {
      statusColor = Colors.green[600]!;
      statusText = 'On track';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.receipt,
            color: statusColor,
            size: 20,
          ),
        ),
        title: Text(
          bill.name,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isOverdue ? Colors.red[700] : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Due: ${_formatDate(bill.dueDate)}',
              style: TextStyle(color: Colors.grey[600]),
            ),
            Text(
              bill.category,
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '\$${bill.amount.toStringAsFixed(2)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isOverdue ? Colors.red[700] : null,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                statusText,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        onTap: () => _showBillDetails(bill),
      ),
    );
  }

  void _showBillDetails(Bill bill) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  bill.name,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Amount', '\$${bill.amount.toStringAsFixed(2)}'),
            _buildDetailRow('Due Date', _formatDate(bill.dueDate)),
            _buildDetailRow('Category', bill.category),
            _buildDetailRow('Status', bill.isPaid ? 'Paid' : 'Unpaid'),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      // TODO: Edit bill
                      Navigator.pop(context);
                    },
                    child: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // TODO: Mark as paid
                      Navigator.pop(context);
                    },
                    child: const Text('Mark Paid'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddBillDialog() {
    _nameController.clear();
    _amountController.clear();
    _categoryController.clear();
    _isRecurring = false;
    _selectedDate = DateTime.now().add(const Duration(days: 30));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Bill'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Bill Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '\$',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _categoryController,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text('Due Date: ${_formatDate(_selectedDate)}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (date != null) {
                    setState(() {
                      _selectedDate = date;
                    });
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = _nameController.text.trim();
              final amount = double.tryParse(_amountController.text) ?? 0.0;
              final category = _categoryController.text.trim();
              
              if (name.isNotEmpty && amount > 0) {
                final financial = Provider.of<FinancialService>(context, listen: false);
                final profile = financial.userProfile;
                
                if (profile != null) {
                  final newBill = Bill(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: name,
                    amount: amount,
                    dueDate: _selectedDate,
                    category: category.isNotEmpty ? category : 'Other',
                    isPaid: false,
                  );
                  
                  financial.addBill(profile.uid, newBill);
                  Navigator.pop(context);
                }
              }
            },
            child: const Text('Add Bill'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }
}