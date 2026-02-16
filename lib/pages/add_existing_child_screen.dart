import "package:feverdream_frontend/widgets/app_scaffold.dart";
import "package:feverdream_frontend/home.dart";
import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";

/// Helper to navigate back to root home
void _openRootHome(BuildContext context, {int index = 0}) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => HomeScreen()),
    (route) => false,
  );
}

class AddExistingChildScreen extends StatefulWidget {
  const AddExistingChildScreen({super.key});

  @override
  State<AddExistingChildScreen> createState() => _AddExistingChildScreenState();
}

class _AddExistingChildScreenState extends State<AddExistingChildScreen> {
  final TextEditingController _codeController = TextEditingController();

  @override
  void initState() {

  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return AppScaffoldWithNav(
      selectedIndex: 0,
      onDestinationSelected: (i) => _openRootHome(context, index: i),
      body: SafeArea(
        child: Column(
          children: [
            // Header with back button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              color: c.headerBackground,
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: c.textPrimary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Text(
                    "Add Child",
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: c.inputFieldBackground,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                    Image.asset(
                      'assets/images/char1.png',
                      width: 150,
                      height: 150,
                    ),
                    const SizedBox(height: 32),

                    Text(
                      "Enter 8-digit code",
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Code input field
                    TextField(
                      controller: _codeController,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFB8D4FF),
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 4,
                      ),
                      decoration: InputDecoration(
                        hintText: "AB12CD34",
                        hintStyle: const TextStyle(
                          color: Colors.white38,
                          letterSpacing: 4,
                        ),
                        filled: true,
                        fillColor: c.cardBackground,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 20,
                        ),
                      ),
                      maxLength: 8,
                      textCapitalization: TextCapitalization.characters,
                    ),
                    const SizedBox(height: 24),

                    Text(
                      "Get code from childs account on\nanother device",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: c.textTertiary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Add to my account button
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
                        onPressed: () {
                          // TODO: validate and add child
                          _validateChildCode();
                          _openRootHome(context);
                        },
                        child: const Text(
                          "Add to my account",
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          ],
        ),
      ),
    );
  }
}

_validateChildCode() {
  // TODO
}

