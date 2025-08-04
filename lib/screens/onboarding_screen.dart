import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/financial_service.dart';
import '../models/user_profile.dart';
import '../auth_service.dart';
import 'dashboard_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  int _currentStep = 0;
  double _monthlyIncome = 0.0;
  double _monthlyExpenses = 0.0;
  double _currentSavings = 0.0;
  final List<FinancialGoal> _financialGoals = [];
  final List<Bill> _bills = [];

  final List<Map<String, dynamic>> _steps = [
    {
      'title': 'Welcome to NeuraWealth',
      'subtitle': 'Let\'s set up your financial profile',
      'icon': Icons.account_balance_wallet,
      'color': Color(0xFF0F766E),
    },
    {
      'title': 'Monthly Income',
      'subtitle': 'How much do you earn each month?',
      'icon': Icons.attach_money,
      'color': Color(0xFF0F766E),
    },
    {
      'title': 'Monthly Expenses',
      'subtitle': 'How much do you spend each month?',
      'icon': Icons.money_off,
      'color': Color(0xFFFF6B6B),
    },
    {
      'title': 'Current Savings',
      'subtitle': 'How much do you have saved?',
      'icon': Icons.savings,
      'color': Color(0xFFFFD93D),
    },
    {
      'title': 'Financial Goals',
      'subtitle': 'What are you saving for?',
      'icon': Icons.flag,
      'color': Color(0xFF0F766E),
    },
    {
      'title': 'Bills & Subscriptions',
      'subtitle': 'Track your recurring expenses',
      'icon': Icons.receipt,
      'color': Color(0xFF0F766E),
    },
    {
      'title': 'You\'re All Set!',
      'subtitle': 'Ready to start your financial journey',
      'icon': Icons.check_circle,
      'color': Color(0xFF0F766E),
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOut));
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < _steps.length - 1) {
      setState(() {
        _currentStep++;
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _animationController.reset();
      _animationController.forward();
    } else {
      _completeOnboarding();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _animationController.reset();
      _animationController.forward();
    }
  }

  void _completeOnboarding() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final financialService = Provider.of<FinancialService>(context, listen: false);
    
    // Create user profile
    final userProfile = UserProfile(
      uid: authService.userId ?? 'user_${DateTime.now().millisecondsSinceEpoch}',
      email: 'user@example.com', // Mock email
      name: 'User', // Mock name
      monthlyIncome: _monthlyIncome,
      monthlyExpenses: _monthlyExpenses,
      currentSavings: _currentSavings,
      goals: _financialGoals,
      bills: _bills,
      createdAt: DateTime.now(),
      lastUpdated: DateTime.now(),
    );
    
    await financialService.saveUserProfile(userProfile);
    
    // Mark user as authenticated
    authService.completeOnboarding();
    
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const DashboardScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Progress bar
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: List.generate(_steps.length, (index) {
                  return Expanded(
                    child: Container(
                      height: 4,
                      margin: EdgeInsets.only(right: index < _steps.length - 1 ? 8 : 0),
                      decoration: BoxDecoration(
                        color: index <= _currentStep
                            ? Theme.of(context).primaryColor
                            : Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                }),
              ),
            ),
            
            // Content
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentStep = index;
                  });
                  _animationController.reset();
                  _animationController.forward();
                },
                itemCount: _steps.length,
                itemBuilder: (context, index) {
                  return FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: _buildStepContent(index),
                    ),
                  );
                },
              ),
            ),
            
            // Navigation buttons
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  if (_currentStep > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _previousStep,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Back'),
                      ),
                    ),
                  if (_currentStep > 0) const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _canProceed() ? _nextStep : null,
                      child: Text(_currentStep == _steps.length - 1 ? 'Get Started' : 'Next'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent(int stepIndex) {
    switch (stepIndex) {
      case 0:
        return _buildWelcomeStep();
      case 1:
        return _buildIncomeStep();
      case 2:
        return _buildExpensesStep();
      case 3:
        return _buildSavingsStep();
      case 4:
        return _buildGoalsStep();
      case 5:
        return _buildBillsStep();
      case 6:
        return _buildCompletionStep();
      default:
        return const SizedBox();
    }
  }

  Widget _buildWelcomeStep() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _steps[0]['icon'],
            size: 80,
            color: _steps[0]['color'],
          ),
          const SizedBox(height: 32),
          Text(
            _steps[0]['title'],
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: _steps[0]['color'],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            _steps[0]['subtitle'],
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildIncomeStep() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _steps[1]['icon'],
            size: 80,
            color: _steps[1]['color'],
          ),
          const SizedBox(height: 32),
          Text(
            _steps[1]['title'],
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: _steps[1]['color'],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            _steps[1]['subtitle'],
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          TextField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Monthly Income',
              prefixText: '\$',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              setState(() {
                _monthlyIncome = double.tryParse(value) ?? 0.0;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildExpensesStep() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _steps[2]['icon'],
            size: 80,
            color: _steps[2]['color'],
          ),
          const SizedBox(height: 32),
          Text(
            _steps[2]['title'],
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: _steps[2]['color'],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            _steps[2]['subtitle'],
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          TextField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Monthly Expenses',
              prefixText: '\$',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              setState(() {
                _monthlyExpenses = double.tryParse(value) ?? 0.0;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSavingsStep() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _steps[3]['icon'],
            size: 80,
            color: _steps[3]['color'],
          ),
          const SizedBox(height: 32),
          Text(
            _steps[3]['title'],
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: _steps[3]['color'],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            _steps[3]['subtitle'],
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          TextField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Current Savings',
              prefixText: '\$',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              setState(() {
                _currentSavings = double.tryParse(value) ?? 0.0;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGoalsStep() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _steps[4]['icon'],
            size: 80,
            color: _steps[4]['color'],
          ),
          const SizedBox(height: 32),
          Text(
            _steps[4]['title'],
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: _steps[4]['color'],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            _steps[4]['subtitle'],
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          _buildFinancialGoalsList(),
        ],
      ),
    );
  }

  Widget _buildFinancialGoalsList() {
    final defaultGoals = [
      {'name': 'Emergency Fund', 'target': 5000.0, 'color': '#FF6B6B'},
      {'name': 'Vacation', 'target': 3000.0, 'color': '#4ECDC4'},
      {'name': 'New Car', 'target': 15000.0, 'color': '#45B7D1'},
    ];

    return Column(
      children: defaultGoals.map((goal) {
        final isSelected = _financialGoals.any((g) => g.name == goal['name'] as String);
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Icon(
              Icons.flag, // Changed from Icons.savings to Icons.flag
              color: Color(int.parse((goal['color'] as String).replaceAll('#', '0xFF'))),
            ),
            title: Text(goal['name'] as String),
            subtitle: Text('\$${(goal['target'] as double).toStringAsFixed(0)}'),
            trailing: Checkbox(
              value: isSelected,
              onChanged: (value) {
                setState(() {
                  if (value == true) {
                                         _financialGoals.add(FinancialGoal(
                       id: DateTime.now().millisecondsSinceEpoch.toString(),
                       name: goal['name'] as String,
                       description: 'Financial goal for ${goal['name']}',
                       targetAmount: goal['target'] as double,
                       currentAmount: 0.0,
                       targetDate: DateTime.now().add(const Duration(days: 365)),
                       category: 'Savings',
                       priority: 'Medium',
                     ));
                  } else {
                    _financialGoals.removeWhere((g) => g.name == goal['name'] as String);
                  }
                });
              },
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBillsStep() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _steps[5]['icon'],
            size: 80,
            color: _steps[5]['color'],
          ),
          const SizedBox(height: 32),
          Text(
            _steps[5]['title'],
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: _steps[5]['color'],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            _steps[5]['subtitle'],
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Text(
            'You can add bills later in the app',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionStep() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _steps[6]['icon'],
            size: 80,
            color: _steps[6]['color'],
          ),
          const SizedBox(height: 32),
          Text(
            _steps[6]['title'],
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: _steps[6]['color'],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            _steps[6]['subtitle'],
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Text(
            'Your financial journey starts now!',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'restaurant':
        return Icons.restaurant;
      case 'directions_car':
        return Icons.directions_car;
      case 'movie':
        return Icons.movie;
      case 'shopping_bag':
        return Icons.shopping_bag;
      case 'home':
        return Icons.home;
      case 'flag': // Added case for new icon
        return Icons.flag;
      default:
        return Icons.category;
    }
  }

  bool _canProceed() {
    switch (_currentStep) {
      case 1:
        return _monthlyIncome > 0;
      case 2:
        return _monthlyExpenses >= 0; // Expenses can be 0
      case 3:
        return _currentSavings >= 0; // Savings can be 0
      case 4:
        return _financialGoals.isNotEmpty;
      case 5:
        return _bills.isNotEmpty; // Bills are added later
      default:
        return true;
    }
  }
} 