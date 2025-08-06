import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../onboarding/glass_card.dart';
import '../providers/dashboard_providers.dart';
import '../providers/auth_providers.dart';
import 'pots_screen.dart';
import 'bills_screen.dart';
import 'gamification_screen.dart';
import 'insights_screen.dart';
import 'analytics_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Trigger initial data load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(dashboardRefreshProvider.notifier).state++;
    });
  }

  Future<void> _refreshData() async {
    ref.read(dashboardRefreshProvider.notifier).state++;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F766E),
              Color(0xFF0D9488),
              Color(0xFF0C4A6E),
            ],
          ),
        ),
        child: RefreshIndicator(
          onRefresh: _refreshData,
          child: SafeArea(
            child: CustomScrollView(
              slivers: [
                _buildAppBar(),
                _buildContent(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          'NeuraWealth',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontFamily: 'System',
          ),
        ),
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF0F766E),
                Color(0xFF0D9488),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return SliverPadding(
      padding: const EdgeInsets.all(16.0),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          _buildWelcomeSection(),
          const SizedBox(height: 24),
          _buildFinancialOverview(),
          const SizedBox(height: 24),
          _buildQuickActions(),
          const SizedBox(height: 24),
          _buildAIInsight(),
        ]),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome back! 👋',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontFamily: 'System',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Let\'s make today a great financial day',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.white.withValues(alpha: 0.8),
                fontFamily: 'System',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialOverview() {
    return Consumer(
      builder: (context, ref, child) {
        final netWorthAsync = ref.watch(netWorthProvider);
        final monthlyBalanceAsync = ref.watch(monthlyBalanceProvider);
        
        return Column(
          children: [
            netWorthAsync.when(
              data: (netWorth) => _buildFinancialCard(
                'Net Worth',
                '\$${netWorth.toStringAsFixed(0)}',
                netWorth > 0 ? '+${((netWorth / 1000) * 100).toStringAsFixed(1)}%' : '0%',
                Icons.account_balance_wallet,
                Colors.green,
                () => _showNetWorthDetail(),
              ),
              loading: () => _buildFinancialCard(
                'Net Worth',
                'Loading...',
                '',
                Icons.account_balance_wallet,
                Colors.green,
                () => _showNetWorthDetail(),
              ),
              error: (error, stack) => _buildFinancialCard(
                'Net Worth',
                'Error',
                '',
                Icons.account_balance_wallet,
                Colors.red,
                () => _showNetWorthDetail(),
              ),
            ),
            const SizedBox(height: 16),
            monthlyBalanceAsync.when(
              data: (monthlyBalance) => _buildFinancialCard(
                'Monthly Balance',
                '\$${monthlyBalance.toStringAsFixed(0)}',
                monthlyBalance > 0 ? '+${((monthlyBalance / 1000) * 100).toStringAsFixed(1)}%' : '0%',
                Icons.trending_up,
                monthlyBalance >= 0 ? Colors.blue : Colors.red,
                () => _showMonthlyBalanceDetail(),
              ),
              loading: () => _buildFinancialCard(
                'Monthly Balance',
                'Loading...',
                '',
                Icons.trending_up,
                Colors.blue,
                () => _showMonthlyBalanceDetail(),
              ),
              error: (error, stack) => _buildFinancialCard(
                'Monthly Balance',
                'Error',
                '',
                Icons.trending_up,
                Colors.red,
                () => _showMonthlyBalanceDetail(),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFinancialCard(
    String title,
    String amount,
    String change,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontFamily: 'System',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      amount,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'System',
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  change,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'System',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontFamily: 'System',
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                'Pots',
                Icons.savings,
                Colors.green[400]!,
                () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const PotsScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                'Bills',
                Icons.receipt_long,
                Colors.orange[400]!,
                () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const BillsScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                'Gamification',
                Icons.stars,
                Colors.amber[400]!,
                () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const GamificationScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                'Insights',
                Icons.psychology,
                Colors.purple[400]!,
                () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const InsightsScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                'Analytics',
                Icons.analytics,
                Colors.indigo[400]!,
                () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const AnalyticsScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'System',
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAIInsight() {
    return Consumer(
      builder: (context, ref, child) {
        final dailyTipAsync = ref.watch(dailyTipProvider);
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AI Insight',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontFamily: 'System',
              ),
            ),
            const SizedBox(height: 16),
            dailyTipAsync.when(
              data: (dailyTip) => GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.purple.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.psychology,
                              color: Colors.purple,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Smart Tip',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'System',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        dailyTip,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontFamily: 'System',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              loading: () => GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.purple.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.psychology,
                          color: Colors.purple,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Loading insight...',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              error: (error, stack) => GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.error,
                          color: Colors.red,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Unable to load insight',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showNetWorthDetail() {
    // Navigate to net worth detail screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Net Worth detail coming soon!')),
    );
  }

  void _showMonthlyBalanceDetail() {
    // Navigate to monthly balance detail screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Monthly Balance detail coming soon!')),
    );
  }
} 