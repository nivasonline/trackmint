import 'package:flutter/material.dart';

import '../services/notification_service.dart';
import '../theme/app_theme.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_SetupStep> _steps = [
    const _SetupStep(
      icon: Icons.notifications_active_rounded,
      gradient: [Color(0xFF6366F1), Color(0xFF4F46E5)],
      title: "Enable Notification Access",
      subtitle: "Required for auto-detecting payments",
      instructions: [
        _Instruction(
          icon: Icons.settings_rounded,
          text: "Tap the button below to open Android Notification Settings.",
        ),
        _Instruction(
          icon: Icons.search_rounded,
          text: "Find \"TrackMint\" in the list of apps.",
        ),
        _Instruction(
          icon: Icons.toggle_on_rounded,
          text: "Toggle it ON and confirm the dialog.",
        ),
        _Instruction(
          icon: Icons.check_circle_rounded,
          text: "Done! The app can now read payment notifications.",
        ),
      ],
      actionLabel: "Open Notification Settings",
      actionIcon: Icons.open_in_new_rounded,
    ),
    const _SetupStep(
      icon: Icons.lock_open_rounded,
      gradient: [Color(0xFFF59E0B), Color(0xFFD97706)],
      title: "Allow Restricted Settings",
      subtitle: "Only if the toggle is greyed out",
      instructions: [
        _Instruction(
          icon: Icons.apps_rounded,
          text: "Go to Phone Settings → Apps → TrackMint.",
        ),
        _Instruction(
          icon: Icons.more_vert_rounded,
          text: "Tap the 3-dot menu (⋮) in the top-right corner.",
        ),
        _Instruction(
          icon: Icons.security_rounded,
          text: "Tap \"Allow restricted settings\" and enter your PIN.",
        ),
        _Instruction(
          icon: Icons.arrow_back_rounded,
          text: "Go back and retry Step 1 — the toggle should now be enabled.",
        ),
      ],
      actionLabel: "Open App Info Settings",
      actionIcon: Icons.info_outline_rounded,
    ),
    const _SetupStep(
      icon: Icons.battery_saver_rounded,
      gradient: [Color(0xFF10B981), Color(0xFF059669)],
      title: "Disable Battery Optimization",
      subtitle: "Ensures notifications work when app is closed",
      instructions: [
        _Instruction(
          icon: Icons.settings_rounded,
          text: "Go to Phone Settings → Battery → Battery Optimization.",
        ),
        _Instruction(
          icon: Icons.search_rounded,
          text: "Find \"TrackMint\" in the list.",
        ),
        _Instruction(
          icon: Icons.do_not_disturb_off_rounded,
          text: "Select \"Don't optimize\" or \"Unrestricted\".",
        ),
        _Instruction(
          icon: Icons.check_circle_rounded,
          text: "The app will now run reliably in the background!",
        ),
      ],
      actionLabel: null,
      actionIcon: null,
    ),
    const _SetupStep(
      icon: Icons.auto_fix_high_rounded,
      gradient: [Color(0xFFEC4899), Color(0xFFDB2777)],
      title: "Auto-Lock & Background Kill",
      subtitle: "For OnePlus, Realme, Xiaomi, Samsung",
      instructions: [
        _Instruction(
          icon: Icons.lock_rounded,
          text: "Open Recent Apps, long-press TrackMint → Tap Lock icon.",
        ),
        _Instruction(
          icon: Icons.settings_rounded,
          text: "Go to Settings → Apps → TrackMint → Battery.",
        ),
        _Instruction(
          icon: Icons.toggle_on_rounded,
          text: "Enable \"Allow background activity\" or \"Auto-launch\".",
        ),
        _Instruction(
          icon: Icons.check_circle_rounded,
          text: "This prevents the OS from killing the app in the background.",
        ),
      ],
      actionLabel: null,
      actionIcon: null,
    ),
    const _SetupStep(
      icon: Icons.receipt_long_rounded,
      gradient: [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
      title: "Test a Payment Notification",
      subtitle: "Verify everything is working",
      instructions: [
        _Instruction(
          icon: Icons.send_rounded,
          text: "Send or receive any UPI payment (PhonePe, GPay, Paytm, etc.)",
        ),
        _Instruction(
          icon: Icons.notifications_rounded,
          text: "A confirmation popup will appear automatically.",
        ),
        _Instruction(
          icon: Icons.add_circle_rounded,
          text: "Tap \"Add\" to save the transaction to TrackMint.",
        ),
        _Instruction(
          icon: Icons.celebration_rounded,
          text: "That's it! Your expense tracker is fully set up! 🎉",
        ),
      ],
      actionLabel: null,
      actionIcon: null,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text("Setup Guide"),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Page indicator
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: Row(
              children: List.generate(_steps.length, (i) {
                final isActive = i == _currentPage;
                final isDone = i < _currentPage;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => _goToPage(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: isActive
                            ? AppTheme.primary
                            : isDone
                                ? AppTheme.primary.withValues(alpha: 0.4)
                                : Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          // Step label
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Row(
              children: [
                Text(
                  "Step ${_currentPage + 1} of ${_steps.length}",
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          // Page view
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _steps.length,
              onPageChanged: (i) => setState(() => _currentPage = i),
              itemBuilder: (context, index) {
                final step = _steps[index];
                return _buildStepPage(step);
              },
            ),
          ),

          // Bottom navigation
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Row(
                children: [
                  // Back button
                  if (_currentPage > 0)
                    Expanded(
                      flex: 1,
                      child: OutlinedButton.icon(
                        onPressed: () => _goToPage(_currentPage - 1),
                        icon: const Icon(Icons.arrow_back_rounded, size: 18),
                        label: const Text("Back"),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.primary,
                          side: const BorderSide(color: AppTheme.primary),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),

                  if (_currentPage > 0) const SizedBox(width: 12),

                  // Next / Done button
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (_currentPage < _steps.length - 1) {
                          _goToPage(_currentPage + 1);
                        } else {
                          Navigator.pop(context);
                        }
                      },
                      icon: Icon(
                        _currentPage < _steps.length - 1
                            ? Icons.arrow_forward_rounded
                            : Icons.check_circle_rounded,
                        size: 20,
                      ),
                      label: Text(
                        _currentPage < _steps.length - 1 ? "Next Step" : "All Done!",
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepPage(_SetupStep step) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Column(
        children: [
          // Hero icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: step.gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: step.gradient[0].withValues(alpha: 0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(step.icon, size: 40, color: Colors.white),
          ),

          const SizedBox(height: 20),

          // Title
          Text(
            step.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
              height: 1.2,
            ),
          ),

          const SizedBox(height: 6),

          // Subtitle
          Text(
            step.subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
          ),

          const SizedBox(height: 24),

          // Instruction cards
          ...step.instructions.asMap().entries.map((entry) {
            final idx = entry.key;
            final instr = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                decoration: AppTheme.glassDecoration(borderRadius: 16),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Step number
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: step.gradient,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            "${idx + 1}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Instruction icon + text
                      Icon(
                        instr.icon,
                        size: 20,
                        color: step.gradient[0],
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          instr.text,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.textPrimary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),

          // Action button (if any)
          if (step.actionLabel != null) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  NotificationService.openNotificationSettings();
                },
                icon: Icon(step.actionIcon, size: 20),
                label: Text(step.actionLabel!),
                style: ElevatedButton.styleFrom(
                  backgroundColor: step.gradient[0],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SetupStep {
  final IconData icon;
  final List<Color> gradient;
  final String title;
  final String subtitle;
  final List<_Instruction> instructions;
  final String? actionLabel;
  final IconData? actionIcon;

  const _SetupStep({
    required this.icon,
    required this.gradient,
    required this.title,
    required this.subtitle,
    required this.instructions,
    this.actionLabel,
    this.actionIcon,
  });
}

class _Instruction {
  final IconData icon;
  final String text;

  const _Instruction({
    required this.icon,
    required this.text,
  });
}
