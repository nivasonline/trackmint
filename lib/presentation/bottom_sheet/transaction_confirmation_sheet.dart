import 'package:flutter/material.dart';

import '../../database/database_helper.dart';
import '../../models/transaction_model.dart';
import '../../services/parser_service.dart';
import '../../theme/app_theme.dart';

class TransactionConfirmationSheet extends StatefulWidget {
  final ParsedTransaction candidate;
  final VoidCallback onConfirmed;

  const TransactionConfirmationSheet({
    super.key,
    required this.candidate,
    required this.onConfirmed,
  });

  static bool _isShowing = false;

  static void show(
    BuildContext context, {
    required ParsedTransaction candidate,
    required VoidCallback onConfirmed,
  }) {
    if (_isShowing) return; // Prevent duplicate bottom sheets from opening!
    _isShowing = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => TransactionConfirmationSheet(
        candidate: candidate,
        onConfirmed: onConfirmed,
      ),
    ).whenComplete(() {
      _isShowing = false;
    });
  }

  @override
  State<TransactionConfirmationSheet> createState() =>
      _TransactionConfirmationSheetState();
}

class _TransactionConfirmationSheetState
    extends State<TransactionConfirmationSheet> {
  late TextEditingController _titleController;
  late TextEditingController _amountController;
  late bool _isIncome;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.candidate.title);
    _amountController = TextEditingController(
        text: widget.candidate.amount.toStringAsFixed(
            widget.candidate.amount.truncateToDouble() == widget.candidate.amount
                ? 0
                : 2));
    _isIncome = widget.candidate.isIncome;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final color = _isIncome ? AppTheme.success : AppTheme.error;

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 20,
        bottom: bottomInset + 24,
      ),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.textSecondary.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                      color: color,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    "Transaction Detected",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, color: AppTheme.textSecondary),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Bank Info Badge
          if (widget.candidate.bank.isNotEmpty || widget.candidate.account != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.account_balance,
                      size: 16, color: AppTheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    "${widget.candidate.bank} ${widget.candidate.account ?? ''}".trim(),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),

          // Title / Merchant Field
          TextField(
            controller: _titleController,
            style: const TextStyle(color: AppTheme.textPrimary),
            decoration: const InputDecoration(
              labelText: "Payee / Title",
              prefixIcon: Icon(Icons.store_rounded, color: AppTheme.textSecondary),
            ),
          ),
          const SizedBox(height: 14),

          // Amount Field
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            decoration: const InputDecoration(
              labelText: "Amount (₹)",
              prefixIcon: Icon(Icons.currency_rupee_rounded, color: AppTheme.textSecondary),
            ),
          ),
          const SizedBox(height: 20),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.textSecondary,
                    side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text("Discard"),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _saveTransaction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isIncome ? AppTheme.success : AppTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text("Add Transaction"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _saveTransaction() async {
    final title = _titleController.text.trim();
    final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;

    if (title.isEmpty || amount <= 0) return;

    final transaction = TransactionModel(
      title: title,
      category: _isIncome ? "Income" : "Expense",
      amount: amount,
      isIncome: _isIncome,
      date: DateTime.now(),
    );

    await DatabaseHelper.instance.insertTransaction(transaction);

    if (mounted) {
      Navigator.pop(context);
      widget.onConfirmed();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Saved $title (₹$amount)"),
          backgroundColor: AppTheme.success,
        ),
      );
    }
  }
}
