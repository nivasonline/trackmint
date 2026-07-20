import 'package:flutter/material.dart';

import '../services/budget_service.dart';
import '../services/export_service.dart';
import '../theme/app_theme.dart';
import 'goals_screen.dart';
import 'setup_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  double _currentBudget = 0.0;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final b = await BudgetService.getMonthlyBudget();
    if (mounted) {
      setState(() {
        _currentBudget = b;
      });
    }
  }

  void _showSetBudgetDialog() {
    final controller = TextEditingController(
      text: _currentBudget > 0 ? _currentBudget.toStringAsFixed(0) : "",
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Set Monthly Budget Limit",
          style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(color: AppTheme.textPrimary),
          decoration: const InputDecoration(
            labelText: "Monthly Budget (₹)",
            hintText: "e.g. 20000",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel", style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              final val = double.tryParse(controller.text.trim()) ?? 0.0;
              await BudgetService.setMonthlyBudget(val);
              if (mounted) {
                Navigator.pop(ctx);
                _loadSettings();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(val > 0
                        ? "Monthly budget set to ₹${val.toStringAsFixed(0)}"
                        : "Monthly budget cleared"),
                  ),
                );
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Future<void> _exportCsv() async {
    final csvData = await ExportService.generateCsv();
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Exported CSV Summary",
          style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: SelectableText(
            csvData,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Close", style: TextStyle(color: AppTheme.primary)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings & Preferences")),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          const SizedBox(height: 8),

          // Budget Section
          _buildSettingsTile(
            icon: Icons.account_balance_wallet_rounded,
            iconColor: AppTheme.primary,
            title: "Monthly Budget Limit",
            subtitle: _currentBudget > 0
                ? "₹${_currentBudget.toStringAsFixed(0)} / month"
                : "No limit set",
            trailing: TextButton(
              onPressed: _showSetBudgetDialog,
              child: Text(
                _currentBudget > 0 ? "Edit" : "Set",
                style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Savings Goals
          _buildSettingsTile(
            icon: Icons.flag_rounded,
            iconColor: AppTheme.success,
            title: "Savings Goals",
            subtitle: "Track targets & progress",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GoalsScreen()),
              );
            },
          ),
          const SizedBox(height: 10),

          // Setup & Permissions Guide
          _buildSettingsTile(
            icon: Icons.tune_rounded,
            iconColor: AppTheme.warning,
            title: "Setup & Permissions Guide",
            subtitle: "Step-by-step setup wizard with all permissions",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SetupScreen()),
              );
            },
          ),
          const SizedBox(height: 10),

          // Export Section
          _buildSettingsTile(
            icon: Icons.download_rounded,
            iconColor: AppTheme.secondary,
            title: "Export Transactions (CSV)",
            subtitle: "Generate CSV spreadsheet output",
            onTap: _exportCsv,
          ),
          const SizedBox(height: 10),

          // App Info
          _buildSettingsTile(
            icon: Icons.info_outline_rounded,
            iconColor: AppTheme.textSecondary,
            title: "TrackMint",
            subtitle: "Version 1.0.0 • On-Device AI Transaction Management",
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      decoration: AppTheme.glassDecoration(borderRadius: 16),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12,
          ),
        ),
        trailing: trailing ??
            (onTap != null
                ? const Icon(Icons.chevron_right_rounded, color: AppTheme.textSecondary)
                : null),
      ),
    );
  }
}
