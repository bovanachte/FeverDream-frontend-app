import "package:feverdream_frontend/api/child_api.dart";
import "package:feverdream_frontend/home.dart";
import "package:feverdream_frontend/models/child/child_request.dart";
import "package:feverdream_frontend/widgets/common/app_scaffold.dart";
import "package:feverdream_frontend/widgets/fever/condition_chip.dart";
import "package:feverdream_frontend/utils/navigation_utils.dart";
import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";
import "package:intl/intl.dart";

class CreateNewChildScreen extends StatefulWidget {
  final int parentId;
  final bool isFromOnboarding;
  const CreateNewChildScreen({
    super.key,
    required this.parentId,
    this.isFromOnboarding = false,
  });

  @override
  State<CreateNewChildScreen> createState() => _CreateNewChildScreenState();
}

class _CreateNewChildScreenState extends State<CreateNewChildScreen> {
  final TextEditingController _nameController = TextEditingController();
  DateTime? _selectedDob;
  final Set<String> _selectedConditions = {};

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // date of birth picker
  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDob ?? DateTime(now.year - 5),
      firstDate: DateTime(now.year - 10),
      lastDate: now,
    );
    if (picked != null) setState(() => _selectedDob = picked);
  }

  bool _submitting = false;

  Future<void> _createChildProfile() async {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      _showError("Please enter your child's name.");
      return;
    }
    if (_selectedDob == null) {
      _showError("Please select a date of birth.");
      return;
    }

    setState(() => _submitting = true);

    try {
      await ChildApi().createChild(
        ChildRequest(
          name: name,
          dateOfBirth: DateFormat('yyyy-MM-dd').format(_selectedDob!),
          medicalHistory: _selectedConditions.isEmpty
              ? null
              : _selectedConditions.join(", "),
          parentIds: [widget.parentId],
        ),
      );

      if (!mounted) return;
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
      if (mounted) {
        _showError("Could not create child profile: $e");
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _toggleCondition(String condition) {
    setState(() {
      if (_selectedConditions.contains(condition)) {
        _selectedConditions.remove(condition);
      } else {
        _selectedConditions.add(condition);
      }
    });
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
                    children: [
                      // Character illustration
                      Image.asset(
                        'assets/images/code.png',
                        width: 150,
                        height: 150,
                      ),
                      const SizedBox(height: 24),

                      // Child's name
                      Text(
                        "Child's name",
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _nameController,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: c.buttonBlue, fontSize: 16),
                        decoration: InputDecoration(
                          hintText: "Emma Johnson",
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
                      ),
                      const SizedBox(height: 20),

                      // Date of birth
                      Text(
                        "Date of birth",
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: _pickDob,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: c.cardBackground,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _selectedDob == null
                                      ? "Select date of birth"
                                      : DateFormat(
                                          'd MMM yyyy',
                                        ).format(_selectedDob!),
                                  style: TextStyle(
                                    color: _selectedDob == null
                                        ? c.textTertiary
                                        : c.textSecondary,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.calendar_today,
                                size: 18,
                                color: c.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Medical history
                      Text(
                        "Medical history",
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Condition chips
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          ConditionChip(
                            label: "Premature birth",
                            selected: _selectedConditions.contains(
                              "Premature birth",
                            ),
                            onTap: () => _toggleCondition("Premature birth"),
                          ),
                          ConditionChip(
                            label: "Febrile seizures",
                            selected: _selectedConditions.contains(
                              "Febrile seizures",
                            ),
                            onTap: () => _toggleCondition("Febrile seizures"),
                          ),
                          ConditionChip(
                            label: "Diabetes",
                            selected: _selectedConditions.contains("Diabetes"),
                            onTap: () => _toggleCondition("Diabetes"),
                          ),
                          ConditionChip(
                            label: "Other",
                            selected: _selectedConditions.contains("Other"),
                            onTap: () => _toggleCondition("Other"),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // Create profile button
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
                          onPressed: _submitting
                              ? null
                              : () => _createChildProfile(),
                          child: Text(
                            "Create profile",
                            style: TextStyle(
                              color: c.onAccent,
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
