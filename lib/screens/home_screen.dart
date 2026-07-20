import 'dart:ui';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/database_helper.dart';
import '../models/transaction_model.dart';
import '../presentation/bottom_sheet/transaction_confirmation_sheet.dart';
import '../services/budget_service.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../widgets/balance_card.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';
import 'analytics_screen.dart';
import 'settings_screen.dart';
import 'transactions_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentIndex = 0;

  late final DashboardPage dashboardPage;
  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();

    dashboardPage = DashboardPage(onViewAll: () => setState(() => currentIndex = 1));

    pages = [
      dashboardPage,
      const TransactionsScreen(),
      const AnalyticsScreen(),
      const SettingsScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: AppTheme.ambientBackground(
        child: IndexedStack(index: currentIndex, children: pages),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.surface.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: NavigationBar(
                  selectedIndex: currentIndex,
                  onDestinationSelected: (index) {
                    setState(() => currentIndex = index);
                  },
                  height: 65,
                  elevation: 0,
                  backgroundColor: Colors.transparent,
                  indicatorColor: AppTheme.primary.withValues(alpha: 0.25),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: "Home",
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.receipt_long_outlined),
                      selectedIcon: Icon(Icons.receipt_long),
                      label: "History",
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.bar_chart_outlined),
                      selectedIcon: Icon(Icons.bar_chart),
                      label: "Analytics",
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.settings_outlined),
                      selectedIcon: Icon(Icons.settings),
                      label: "Settings",
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        elevation: 6,
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
          );

          setState(() {});
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}


class DashboardPage extends StatefulWidget {
  final VoidCallback? onViewAll;
  const DashboardPage({super.key, this.onViewAll});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<TransactionModel> transactions = [];

  double balance = 0;
  double income = 0;
  double expense = 0;
  double monthlyBudget = 0;
  double monthlySpend = 0;

  @override
  void initState() {
    super.initState();
    loadData();
    _checkFirstLaunchSetup();
    NotificationService.onTransactionDetected = (parsed) {
      if (mounted) {
        TransactionConfirmationSheet.show(
          context,
          candidate: parsed,
          onConfirmed: loadData,
        );
      }
    };
  }

  Future<void> _checkFirstLaunchSetup() async {
    final completed =
        await DatabaseHelper.instance.getSetting('has_completed_onboarding');
    if (completed != 'true') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _showFirstLaunchSetupDialog();
        }
      });
    }
  }

  void _showFirstLaunchSetupDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        title: const Column(
          children: [
            Icon(Icons.auto_awesome, color: AppTheme.primary, size: 36),
            SizedBox(height: 10),
            Text(
              "Welcome to TrackMint",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        content: SizedBox(
          width: MediaQuery.of(context).size.width * 0.9,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "To automatically detect payment alerts from your bank, Zomato, Swiggy, GPay, and Paytm, please enable Notification Access.",
                  style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.lightbulb_outline,
                              size: 15, color: AppTheme.primary),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              "Helpful Tip (ColorOS / OxygenOS):",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                   color: AppTheme.primary),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4),
                      Text(
                        "If the toggle is greyed out, tap 3 dots (⋮) in App Info -> 'Allow restricted settings' -> Enter PIN.",
                         style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        actions: [
          Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await DatabaseHelper.instance
                        .setSetting('has_completed_onboarding', 'true');
                    if (mounted) Navigator.pop(ctx);
                    NotificationService.openNotificationSettings();
                  },
                  icon: const Icon(Icons.notifications_active, size: 18),
                  label: const Text("Enable Notification Access"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: AppTheme.surface,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () async {
                  await DatabaseHelper.instance
                      .setSetting('has_completed_onboarding', 'true');
                  if (mounted) Navigator.pop(ctx);
                },
                 child: const Text("Skip for now",
                     style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> loadData() async {
    final list = await DatabaseHelper.instance.getTransactions();
    final b = await BudgetService.getMonthlyBudget();
    final s = await BudgetService.getMonthlySpend();

    double bal = 0;
    double inc = 0;
    double exp = 0;

    for (final t in list) {
      if (t.isIncome) {
        inc += t.amount;
        bal += t.amount;
      } else {
        exp += t.amount;
        bal -= t.amount;
      }
    }

    if (mounted) {
      setState(() {
        transactions = list;
        balance = bal;
        income = inc;
        expense = exp;
        monthlyBudget = b;
        monthlySpend = s;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final budgetProgress =
        monthlyBudget > 0 ? (monthlySpend / monthlyBudget).clamp(0.0, 1.0) : 0.0;
    final isOverBudget = monthlySpend > monthlyBudget;

    return RefreshIndicator(
      onRefresh: loadData,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Welcome back",
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    "TrackMint",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: const Icon(Icons.notifications_none,
                    color: AppTheme.primary),
              ),
            ],
          ),

          const SizedBox(height: 20),

          BalanceCard(balance: balance),

          if (monthlyBudget > 0) ...[
            const SizedBox(height: 16),
            Container(
              decoration: AppTheme.glassDecoration(
                borderRadius: 20,
                borderOpacity: isOverBudget ? 0.0 : 0.1,
              ).copyWith(
                border: isOverBudget
                    ? Border.all(color: AppTheme.error.withValues(alpha: 0.3))
                    : Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isOverBudget
                              ? Icons.warning_amber_rounded
                              : Icons.pie_chart_outline,
                          size: 18,
                          color: isOverBudget
                              ? AppTheme.error
                              : AppTheme.primary,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            "Monthly Spend Limit",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "₹${monthlySpend.toStringAsFixed(0)} / ₹${monthlyBudget.toStringAsFixed(0)}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: isOverBudget
                                ? AppTheme.error
                                : AppTheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Refined Loading / Progress Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: budgetProgress,
                        minHeight: 10,
                        backgroundColor: AppTheme.surfaceLight,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isOverBudget
                              ? AppTheme.error
                              : (budgetProgress > 0.8
                                  ? AppTheme.warning
                                  : AppTheme.primary),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isOverBudget
                              ? "Budget Exceeded by ₹${(monthlySpend - monthlyBudget).toStringAsFixed(0)}"
                              : "Remaining: ₹${(monthlyBudget - monthlySpend).toStringAsFixed(0)}",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isOverBudget
                                ? AppTheme.error
                                : AppTheme.textSecondary,
                          ),
                        ),
                        Text(
                          "${(budgetProgress * 100).toStringAsFixed(0)}%",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isOverBudget
                                ? AppTheme.error
                                : AppTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: SummaryCard(
                  title: "Income",
                  amount: "₹ ${income.toStringAsFixed(0)}",
                  icon: Icons.arrow_downward,
                  color: AppTheme.success,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SummaryCard(
                  title: "Expense",
                  amount: "₹ ${expense.toStringAsFixed(0)}",
                  icon: Icons.arrow_upward,
                  color: AppTheme.error,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // ── Monthly Insights Section ──
          _buildMonthlyInsightsSection(),

          const SizedBox(height: 24),

          // ── Top Spending Categories ──
          _buildCategoryBreakdown(),

          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Recent Activity",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: AppTheme.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () {
                  widget.onViewAll?.call();
                },
                child: const Text(
                  "View All",
                  style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          if (transactions.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              decoration: AppTheme.glassDecoration(borderRadius: 16),
              child: const Center(
                child: Column(
                  children: [
                    Icon(Icons.receipt_long, size: 48, color: AppTheme.textSecondary),
                    SizedBox(height: 12),
                    Text(
                      "No transactions yet",
                      style: TextStyle(
                        fontSize: 16,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          ...transactions.map(
            (t) => Dismissible(
              key: Key(t.id.toString()),
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: AppTheme.error,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              direction: DismissDirection.endToStart,
              onDismissed: (_) async {
                await DatabaseHelper.instance.deleteTransaction(t.id!);
                loadData();

                if (!mounted) return;

                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text("${t.title} deleted")));
              },
              child: TransactionTile(transaction: t),
            ),
          ),

          const SizedBox(height: 120),
        ],
      ),
    );
  }

  Widget _buildMonthlyInsightsSection() {
    final now = DateTime.now();

    // Get this month's transactions
    final monthTxns = transactions.where((t) {
      return t.date.year == now.year && t.date.month == now.month;
    }).toList();

    final monthIncome = monthTxns
        .where((t) => t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
    final monthExpense = monthTxns
        .where((t) => !t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);

    // Build last 7 days bar chart data
    final List<BarChartGroupData> barGroups = [];
    final List<String> dayLabels = [];

    for (int i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final dayStr = DateFormat('EEE').format(day);
      dayLabels.add(dayStr);

      final dayExpense = transactions
          .where((t) =>
              !t.isIncome &&
              t.date.year == day.year &&
              t.date.month == day.month &&
              t.date.day == day.day)
          .fold(0.0, (sum, t) => sum + t.amount);

      final dayIncome = transactions
          .where((t) =>
              t.isIncome &&
              t.date.year == day.year &&
              t.date.month == day.month &&
              t.date.day == day.day)
          .fold(0.0, (sum, t) => sum + t.amount);

      barGroups.add(
        BarChartGroupData(
          x: 6 - i,
          barRods: [
            BarChartRodData(
              toY: dayExpense,
              color: const Color(0xFFEF4444),
              width: 8,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            ),
            BarChartRodData(
              toY: dayIncome,
              color: const Color(0xFF10B981),
              width: 8,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            ),
          ],
          barsSpace: 3,
        ),
      );
    }

    final monthName = DateFormat('MMMM yyyy').format(now);

    return GlassCard(
      borderRadius: 20,
      padding: const EdgeInsets.all(18),
      blur: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF4F46E5).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.insights_rounded,
                  color: Color(0xFF4F46E5),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Monthly Insights",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      monthName,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Monthly totals row
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "Income",
                        style: TextStyle(fontSize: 11, color: Color(0xFF10B981)),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          "\u20B9${monthIncome.toStringAsFixed(0)}",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF10B981),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "Expense",
                        style: TextStyle(fontSize: 11, color: Color(0xFFEF4444)),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          "\u20B9${monthExpense.toStringAsFixed(0)}",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFEF4444),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B5CF6).withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "Savings",
                        style: TextStyle(fontSize: 11, color: Color(0xFFA78BFA), fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          "\u20B9${(monthIncome - monthExpense).toStringAsFixed(0)}",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFA78BFA),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // 7-day bar chart
          Text(
            "Last 7 Days",
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 12),

          SizedBox(
            height: 160,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: _getMaxY(barGroups),
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final label = rodIndex == 0 ? "Expense" : "Income";
                      return BarTooltipItem(
                        "$label\n\u20B9${rod.toY.toStringAsFixed(0)}",
                        const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx >= 0 && idx < dayLabels.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              dayLabels[idx],
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppTheme.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: _getMaxY(barGroups) / 4,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: Colors.white.withValues(alpha: 0.08),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: barGroups,
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _legendDot(const Color(0xFFEF4444), "Expense"),
              const SizedBox(width: 20),
              _legendDot(const Color(0xFF10B981), "Income"),
            ],
          ),
        ],
      ),
    );
  }

  double _getMaxY(List<BarChartGroupData> groups) {
    double max = 100;
    for (final g in groups) {
      for (final rod in g.barRods) {
        if (rod.toY > max) max = rod.toY;
      }
    }
    return max * 1.2;
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildCategoryBreakdown() {
    final now = DateTime.now();
    final monthExpenses = transactions.where((t) {
      return !t.isIncome &&
          t.date.year == now.year &&
          t.date.month == now.month;
    }).toList();

    if (monthExpenses.isEmpty) return const SizedBox.shrink();

    final Map<String, double> byPayee = {};
    for (final t in monthExpenses) {
      final key = t.title.length > 20 ? t.title.substring(0, 20) : t.title;
      byPayee[key] = (byPayee[key] ?? 0) + t.amount;
    }

    final sortedEntries = byPayee.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final topEntries = sortedEntries.take(5).toList();
    final totalExpense = monthExpenses.fold(0.0, (s, t) => s + t.amount);

    final categoryColors = [
      const Color(0xFF6366F1),
      const Color(0xFFF59E0B),
      const Color(0xFFEC4899),
      const Color(0xFF14B8A6),
      const Color(0xFFF97316),
    ];

    final pieSections = topEntries.asMap().entries.map((entry) {
      final i = entry.key;
      final e = entry.value;
      return PieChartSectionData(
        value: e.value,
        color: categoryColors[i % categoryColors.length],
        radius: 28,
        title: "",
      );
    }).toList();

    return GlassCard(
      borderRadius: 20,
      padding: const EdgeInsets.all(18),
      blur: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEC4899).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.donut_small_rounded,
                  color: Color(0xFFEC4899),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  "Top Spending",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              SizedBox(
                width: 90,
                height: 90,
                child: PieChart(
                  PieChartData(
                    sections: pieSections,
                    sectionsSpace: 2,
                    centerSpaceRadius: 18,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  children: topEntries.asMap().entries.map((entry) {
                    final i = entry.key;
                    final e = entry.value;
                    final pct = totalExpense > 0
                        ? (e.value / totalExpense * 100).toStringAsFixed(0)
                        : "0";
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: categoryColors[i % categoryColors.length],
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              e.key,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                          Text(
                            "\u20B9${e.value.toStringAsFixed(0)}",
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            "$pct%",
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
