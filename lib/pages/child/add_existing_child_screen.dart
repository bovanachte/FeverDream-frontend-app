import 'package:feverdream_frontend/api/child_api.dart';
import 'package:feverdream_frontend/home.dart';
import 'package:feverdream_frontend/widgets/common/app_scaffold.dart';
import 'package:feverdream_frontend/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:feverdream_frontend/utils/navigation_utils.dart';

class AddExistingChildScreen extends StatefulWidget {
  final int parentId;
  final bool isFromOnboarding;

  const AddExistingChildScreen({
    super.key,
    required this.parentId,
    this.isFromOnboarding = false,
  });

  @override
  State<AddExistingChildScreen> createState() => _AddExistingChildScreenState();
}

class _AddExistingChildScreenState extends State<AddExistingChildScreen> {
  final TextEditingController _codeController = TextEditingController();
  bool _isLinking = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _linkChild() async {
    if (_isLinking) return;

    final code = _codeController.text.trim().toUpperCase();
    if (code.isEmpty) {
      final c = AppColors.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Please enter a child code"),
          backgroundColor: c.errorRed,
        ),
      );
      return;
    }

    setState(() => _isLinking = true);

    try {
      await ChildApi().linkExistingChild(parentId: widget.parentId, code: code);

      if (!mounted) return;
      final c = AppColors.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Child linked successfully"),
          backgroundColor: c.successGreen,
        ),
      );
      if (widget.isFromOnboarding) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => HomeScreen(key: HomeScreen.navigatorKey),
          ),
          (route) => false,
        );
      } else {
        openRootHome(context);
      }
    } catch (e) {
      if (!mounted) return;
      final c = AppColors.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: c.errorRed,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLinking = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return AppScaffoldWithNav(
      selectedIndex: 0,
      onDestinationSelected: (i) {
        if (widget.isFromOnboarding) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (_) => HomeScreen(key: HomeScreen.navigatorKey),
            ),
            (route) => false,
          );
        } else {
          openRootHome(context, index: i);
        }
      },
      body: SafeArea(
        child: Column(
          children: [
            // Header with back button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: c.headerBackground,
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: c.textPrimary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Add Existing Child",
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Link an existing child profile",
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Enter the child code that was shared with you. "
                      "This will link the existing child profile to your account.",
                      style: TextStyle(color: c.textSecondary, fontSize: 13),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      "Child code",
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _codeController,
                      textCapitalization: TextCapitalization.characters,
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        hintText: "e.g. CHILD-5-EMM",
                        hintStyle: TextStyle(color: c.textTertiary),
                        filled: true,
                        fillColor: c.cardBackground,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 16,
                        ),
                      ),
                      style: TextStyle(color: c.buttonBlue, fontSize: 16),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: c.buttonPink,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: _isLinking ? null : _linkChild,
                        child: Text(
                          _isLinking ? "Linking..." : "Link Child",
                          style: TextStyle(
                            color: c.onAccent,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      "Need help?",
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Ask the other caregiver to open the child profile page and share the code with you. "
                      "Then paste it here to link the profile.",
                      style: TextStyle(color: c.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
