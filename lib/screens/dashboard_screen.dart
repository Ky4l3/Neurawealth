import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../auth_service.dart';
import '../onboarding/glass_card.dart';
import '../providers/dashboard_providers.dart';
import 'net_worth_detail_screen.dart';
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

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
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
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    ref.read(dashboardRefreshProvider.notifier).state++;
  }

  @override
  Widget build(BuildContext context) {
    final authService = ref.watch(authServiceProvider);
    
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F766E), // Teal
              Color(0xFF0D9488), // Deep Blue
            ],
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _refreshData,
            color: Colors.white,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(authService),
                        const SizedBox(height: 24),
                        _buildNetWorthCard(),
                        const SizedBox(height: 16),
                        _buildMonthlyBalanceCard(),
                        const SizedBox(height: 16),
                        _buildAIInsightCard(),
                        const SizedBox(height: 24),
                        _buildSpendingBreakdown(),
                        const SizedBox(height: 16),
                        _buildQuickActions(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AuthService authService) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome back!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontFamily: 'SF Pro Display',
              ),
            ),
            Text(
              authService.currentUser?.email ?? 'user@example.com',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.8),
                fontFamily: 'SF Pro Text',
              ),
            ),
          ],
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: Colors.white),
          onSelected: (value) {
            if (value == 'logout') {
              authService.signOut();
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'logout',
              child: Row(
                children: [
                  Icon(Icons.logout),
                  SizedBox(width: 8),
                  Text('Logout'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNetWorthCard() {
    return Hero(
      tag: 'net_worth_card',
      child: GestureDetector(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const NetWorthDetailScreen(),
            ),
          );
        },
        child: GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Net Worth',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontFamily: 'SF Pro Display',
                    ),
                  ),
                  Icon(
                    Icons.account_balance_wallet,
                    color: Colors.white,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '\$12,450.00',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.green[400],
                  fontFamily: 'SF Pro Display',
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.trending_up, color: Colors.green[400], size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '+12.5% this month',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.green[400],
                      fontFamily: 'SF Pro Text',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMonthlyBalanceCard() {
    return Hero(
      tag: 'monthly_balance_card',
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Monthly Balance',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    fontFamily: 'SF Pro Display',
                  ),
                ),
                Icon(
                  Icons.trending_up,
                  color: Colors.green[400],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '\$2,150.00',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.green[400],
                fontFamily: 'SF Pro Display',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Income: \$5,000 | Expenses: \$2,850',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.8),
                fontFamily: 'SF Pro Text',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAIInsightCard() {
    return Consumer(
      builder: (context, ref, child) {
        final dailyTipAsync = ref.watch(dailyTipProvider);
        
        return GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.psychology,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'AI Insight',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontFamily: 'SF Pro Display',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              dailyTipAsync.when(
                data: (tip) => Text(
                  tip ?? 'Complete your profile to get personalized financial insights!',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontFamily: 'SF Pro Text',
                  ),
                ),
                loading: () => const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
                error: (_, __) => Text(
                  'Complete your profile to get personalized financial insights!',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontFamily: 'SF Pro Text',
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSpendingBreakdown() {
    return Consumer(
      builder: (context, ref, child) {
        final spendingAsync = ref.watch(spendingBreakdownProvider);
        
        return spendingAsync.when(
          data: (categories) {

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Spending Breakdown',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontFamily: 'SF Pro Display',
          ),
        ),
        const SizedBox(height: 16),
        GlassCard(
          child: Column(
            children: [
              ...categories.map((category) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                                             Container(
                         width: 12,
                         height: 12,
                         decoration: BoxDecoration(
                           color: _getColorFromString(category['color'] as String),
                           borderRadius: BorderRadius.circular(6),
                         ),
                       ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          category['name'] as String,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white,
                            fontFamily: 'SF Pro Text',
                          ),
                        ),
                      ),
                      Text(
                        '\$${category['amount']}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'SF Pro Text',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${category['percentage']}%',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontFamily: 'SF Pro Text',
                        ),
                      ),
                    ],
                  ),
                );
              }),
                         ],
           ),
         ),
       ],
     );
           },
           loading: () => const Center(
             child: CircularProgressIndicator(color: Colors.white),
           ),
           error: (_, __) => const Center(
             child: Text(
               'Failed to load spending data',
               style: TextStyle(color: Colors.white),
             ),
           ),
         );
       },
     );
   }

   Color _getColorFromString(String colorName) {
     switch (colorName.toLowerCase()) {
       case 'blue': return Colors.blue;
       case 'orange': return Colors.orange;
       case 'green': return Colors.green;
       case 'purple': return Colors.purple;
       case 'pink': return Colors.pink;
       case 'yellow': return Colors.yellow;
       case 'red': return Colors.red;
       case 'grey': return Colors.grey;
       default: return Colors.grey;
     }
   }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontFamily: 'SF Pro Display',
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                'Budget',
                Icons.category,
                Colors.blue[400]!,
                () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Budget screen coming soon!')),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                'Bills',
                Icons.receipt,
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
            const SizedBox(width: 12),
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

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontFamily: 'SF Pro Text',
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
} 