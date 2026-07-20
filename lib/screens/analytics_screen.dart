import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/transaction_model.dart';
import '../services/analytics_service.dart';
import '../theme/app_theme.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  List<TransactionModel> transactions = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() => isLoading = true);
    final data = await DatabaseHelper.instance.getTransactions();
    if (mounted) {
      setState(() {
        transactions = data;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final income = AnalyticsService.totalIncome(transactions);
    final expense = AnalyticsService.totalExpense(transactions);
    final netBalance = income - expense;

    final pieSections = <PieChartSectionData>[];
    if (income > 0) {
      pieSections.add(PieChartSectionData(
        value: income,
        title: "Income",
        color: AppTheme.success,
        radius: 50,
        titleStyle: const TextStyle(
            fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13),
      ));
    }
    if (expense > 0) {
      pieSections.add(PieChartSectionData(
        value: expense,
        title: "Expense",
        color: AppTheme.error,
        radius: 50,
        titleStyle: const TextStyle(
            fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13),
      ));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Analytics & Trends")),
      body: RefreshIndicator(
        onRefresh: load,
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Overview Cards Row
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricCard(
                          "Total Income",
                          "₹${income.toStringAsFixed(0)}",
                          AppTheme.success,
                          Icons.arrow_downward_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricCard(
                          "Total Expense",
                          "₹${expense.toStringAsFixed(0)}",
                          AppTheme.error,
                          Icons.arrow_upward_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildMetricCard(
                    "Net Cashflow Balance",
                    "₹${netBalance.toStringAsFixed(0)}",
                    netBalance >= 0 ? AppTheme.primary : AppTheme.warning,
                    Icons.account_balance_wallet_rounded,
                  ),

                  const SizedBox(height: 24),
                  const Text(
                    "Income vs Expense Distribution",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Container(
                    height: 220,
                    padding: const EdgeInsets.all(16),
                    decoration: AppTheme.glassDecoration(borderRadius: 20),
                    child: pieSections.isEmpty
                        ? const Center(
                            child: Text(
                              "No transaction data available",
                              style: TextStyle(color: AppTheme.textSecondary),
                            ),
                          )
                        : PieChart(
                            PieChartData(
                              sections: pieSections,
                              sectionsSpace: 3,
                              centerSpaceRadius: 40,
                            ),
                          ),
                  ),

                  const SizedBox(height: 24),
                  const Text(
                    "Transactions Summary",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: AppTheme.glassDecoration(borderRadius: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Total Recorded Transactions",
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          "${transactions.length}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: AppTheme.textPrimary,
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

  Widget _buildMetricCard(
      String title, String amount, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.glassDecoration(borderRadius: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    amount,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
