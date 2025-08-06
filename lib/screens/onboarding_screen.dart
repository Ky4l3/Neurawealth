import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../theme/app_theme.dart';
import '../services/firebase_service.dart';
import '../models/user_profile.dart';
import '../models/bill.dart';
import '../models/category.dart';
import '../models/goal.dart';
import '../models/pot.dart';
import '../providers/auth_providers.dart';
import 'package:uuid/uuid.dart';
import 'dashboard_screen.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final Uuid _uuid = const Uuid();

  // Form controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _incomeController = TextEditingController();
  final TextEditingController _billNameController = TextEditingController();
  final TextEditingController _billAmountController = TextEditingController();
  final TextEditingController _categoryNameController = TextEditingController();
  final TextEditingController _categoryBudgetController = TextEditingController();
  final TextEditingController _goalNameController = TextEditingController();
  final TextEditingController _goalAmountController = TextEditingController();
  final TextEditingController _goalDescriptionController = TextEditingController();

  // Data storage
  String _selectedName = '';
  double _selectedIncome = 0.0;
  final List<Bill> _bills = [];
  final List<Category> _categories = [];
  final List<Goal> _goals = [];

  // Animation controllers
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    _nameController.dispose();
    _incomeController.dispose();
    _billNameController.dispose();
    _billAmountController.dispose();
    _categoryNameController.dispose();
    _categoryBudgetController.dispose();
    _goalNameController.dispose();
    _goalAmountController.dispose();
    _goalDescriptionController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 4) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });
    HapticFeedback.lightImpact();
  }

  Future<void> _completeOnboarding() async {
    try {
      final user = ref.read(authStateProvider).value;
      if (user == null) return;
      final firebaseService = ref.read(firebaseServiceProvider);

      // Create user profile
      final userProfile = UserProfile(
        uid: user.uid,
        email: user.email ?? '',
        name: _selectedName,
        monthlyIncome: _selectedIncome,
        monthlyExpenses: _bills.fold(0.0, (sum, bill) => sum + bill.amount),
        currentSavings: 0.0,
        createdAt: DateTime.now(),
        lastUpdated: DateTime.now(),
        hasCompletedOnboarding: true,
      );

      await firebaseService.createUserProfile(userProfile);
      
      // Save bills
      for (final bill in _bills) {
        await firebaseService.addBill(user.uid, bill);
      }
      
      // Save categories
      for (final category in _categories) {
        await firebaseService.addCategory(user.uid, category);
      }
      
      // Save goals
      for (final goal in _goals) {
        await firebaseService.addGoal(user.uid, goal);
      }
      
      // Create pots for goals
      for (final goal in _goals) {
        final pot = Pot(
          id: _uuid.v4(),
          name: goal.name,
          targetAmount: goal.targetAmount,
          currentAmount: 0.0,
          color: _getRandomColor(),
          createdAt: DateTime.now(),
          description: goal.description,
        );
        await firebaseService.addPot(user.uid, pot);
      }

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const DashboardScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error completing onboarding: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  Color _getRandomColor() {
    final colors = [
      AppTheme.accent,
      AppTheme.success,
      AppTheme.warning,
      Colors.purple,
      Colors.blue,
      Colors.green,
    ];
    return colors[_goals.length % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.primaryGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Progress bar
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: List.generate(5, (index) {
                    return Expanded(
                      child: Container(
                        height: 4,
                        margin: EdgeInsets.only(
                          right: index < 4 ? 8 : 0,
                        ),
                        decoration: BoxDecoration(
                          color: index <= _currentPage
                              ? AppTheme.accent
                              : AppTheme.glassBorder,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              
              // Page content
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: _onPageChanged,
                  children: [
                    _buildWelcomeStep(),
                    _buildIncomeStep(),
                    _buildBillsStep(),
                    _buildCategoriesStep(),
                    _buildGoalsStep(),
                  ],
                ),
              ),
              
              // Navigation buttons
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (_currentPage > 0)
                      TextButton(
                        onPressed: _previousPage,
                        child: const Text('Back'),
                      )
                    else
                      const SizedBox.shrink(),
                    
                    ElevatedButton(
                      onPressed: _currentPage == 4 ? _completeOnboarding : _nextPage,
                      child: Text(_currentPage == 4 ? 'Complete' : 'Next'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeStep() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                decoration: AppTheme.glassmorphicDecoration,
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  children: [
                    Icon(
                      Icons.account_balance_wallet,
                      size: 64,
                      color: AppTheme.accent,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Welcome to NeuraWealth',
                      style: Theme.of(context).textTheme.displaySmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Let\'s set up your financial profile to get started with smart money management.',
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Your Name',
                        prefixIcon: Icon(Icons.person),
                      ),
                      onChanged: (value) {
                        _selectedName = value;
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIncomeStep() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                decoration: AppTheme.glassmorphicDecoration,
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  children: [
                    Icon(
                      Icons.attach_money,
                      size: 64,
                      color: AppTheme.accent,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Monthly Income',
                      style: Theme.of(context).textTheme.displaySmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'This helps us calculate your budget and savings potential.',
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    TextFormField(
                      controller: _incomeController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Monthly Income',
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      onChanged: (value) {
                        _selectedIncome = double.tryParse(value) ?? 0.0;
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBillsStep() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Container(
                decoration: AppTheme.glassmorphicDecoration,
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long,
                      size: 48,
                      color: AppTheme.accent,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Recurring Bills',
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add your monthly bills to track expenses',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: _bills.length + 1,
                  itemBuilder: (context, index) {
                    if (index == _bills.length) {
                      return _buildAddBillForm();
                    }
                    return _buildBillCard(_bills[index]);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddBillForm() {
    return Container(
      decoration: AppTheme.glassmorphicDecorationSmall,
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        children: [
          TextFormField(
            controller: _billNameController,
            decoration: const InputDecoration(
              labelText: 'Bill Name',
              prefixIcon: Icon(Icons.receipt),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _billAmountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Amount',
              prefixIcon: Icon(Icons.attach_money),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              final name = _billNameController.text.trim();
              final amount = double.tryParse(_billAmountController.text) ?? 0.0;
              
              if (name.isNotEmpty && amount > 0) {
                final bill = Bill(
                  id: _uuid.v4(),
                  name: name,
                  amount: amount,
                  dueDate: DateTime.now().add(const Duration(days: 30)),
                  category: 'Utilities',
                  isPaid: false,
                  frequency: 'monthly',
                  notes: '',
                  createdAt: DateTime.now(),
                );
                
                setState(() {
                  _bills.add(bill);
                });
                
                _billNameController.clear();
                _billAmountController.clear();
                
                HapticFeedback.lightImpact();
              }
            },
            child: const Text('Add Bill'),
          ),
        ],
      ),
    );
  }

  Widget _buildBillCard(Bill bill) {
    return Container(
      decoration: AppTheme.glassmorphicDecorationSmall,
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bill.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '\$${bill.amount.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                _bills.remove(bill);
              });
              HapticFeedback.lightImpact();
            },
            icon: const Icon(Icons.delete),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesStep() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Container(
                decoration: AppTheme.glassmorphicDecoration,
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Icon(
                      Icons.category,
                      size: 48,
                      color: AppTheme.accent,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Spending Categories',
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Create categories to track your spending',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: _categories.length + 1,
                  itemBuilder: (context, index) {
                    if (index == _categories.length) {
                      return _buildAddCategoryForm();
                    }
                    return _buildCategoryCard(_categories[index]);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddCategoryForm() {
    return Container(
      decoration: AppTheme.glassmorphicDecorationSmall,
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        children: [
          TextFormField(
            controller: _categoryNameController,
            decoration: const InputDecoration(
              labelText: 'Category Name',
              prefixIcon: Icon(Icons.category),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _categoryBudgetController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Monthly Budget',
              prefixIcon: Icon(Icons.attach_money),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              final name = _categoryNameController.text.trim();
              final budget = double.tryParse(_categoryBudgetController.text) ?? 0.0;
              
              if (name.isNotEmpty && budget > 0) {
                final category = Category(
                  id: _uuid.v4(),
                  name: name,
                  budget: budget,
                  color: _getRandomColor(),
                  createdAt: DateTime.now(),
                );
                
                setState(() {
                  _categories.add(category);
                });
                
                _categoryNameController.clear();
                _categoryBudgetController.clear();
                
                HapticFeedback.lightImpact();
              }
            },
            child: const Text('Add Category'),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(Category category) {
    return Container(
      decoration: AppTheme.glassmorphicDecorationSmall,
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: category.color,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '\$${category.budget.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                _categories.remove(category);
              });
              HapticFeedback.lightImpact();
            },
            icon: const Icon(Icons.delete),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalsStep() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Container(
                decoration: AppTheme.glassmorphicDecoration,
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Icon(
                      Icons.flag,
                      size: 48,
                      color: AppTheme.accent,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Savings Goals',
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Set financial goals to work towards',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: _goals.length + 1,
                  itemBuilder: (context, index) {
                    if (index == _goals.length) {
                      return _buildAddGoalForm();
                    }
                    return _buildGoalCard(_goals[index]);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddGoalForm() {
    return Container(
      decoration: AppTheme.glassmorphicDecorationSmall,
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        children: [
          TextFormField(
            controller: _goalNameController,
            decoration: const InputDecoration(
              labelText: 'Goal Name',
              prefixIcon: Icon(Icons.flag),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _goalAmountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Target Amount',
              prefixIcon: Icon(Icons.attach_money),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _goalDescriptionController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Description (Optional)',
              prefixIcon: Icon(Icons.description),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              final name = _goalNameController.text.trim();
              final amount = double.tryParse(_goalAmountController.text) ?? 0.0;
              final description = _goalDescriptionController.text.trim();
              
              if (name.isNotEmpty && amount > 0) {
                final goal = Goal(
                  id: _uuid.v4(),
                  name: name,
                  description: description,
                  targetAmount: amount,
                  currentAmount: 0.0,
                  targetDate: DateTime.now().add(const Duration(days: 365)),
                  category: 'Savings',
                  priority: 'medium',
                  createdAt: DateTime.now(),
                );
                
                setState(() {
                  _goals.add(goal);
                });
                
                _goalNameController.clear();
                _goalAmountController.clear();
                _goalDescriptionController.clear();
                
                HapticFeedback.lightImpact();
              }
            },
            child: const Text('Add Goal'),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalCard(Goal goal) {
    return Container(
      decoration: AppTheme.glassmorphicDecorationSmall,
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '\$${goal.targetAmount.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    _goals.remove(goal);
                  });
                  HapticFeedback.lightImpact();
                },
                icon: const Icon(Icons.delete),
              ),
            ],
          ),
          if (goal.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              goal.description,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
} 