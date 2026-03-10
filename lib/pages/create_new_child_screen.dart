import "dart:convert";

import "package:feverdream_frontend/config/api_config.dart";
import "package:feverdream_frontend/widgets/app_scaffold.dart";
import "package:feverdream_frontend/home.dart";
import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";
import "package:http/http.dart" as http;
import "package:intl/intl.dart";

/// Helper to navigate back to root home
void _openRootHome(BuildContext context, {int index = 0}) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => HomeScreen()),
    (route) => false,
  );
}

class CreateNewChildScreen extends StatefulWidget {
  final int parentId;
  const CreateNewChildScreen({super.key, required this.parentId});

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
      final dobText = DateFormat('yyyy-MM-dd').format(_selectedDob!);
      final body = jsonEncode({
        "name": name,
        "date_of_birth": dobText,
        "medical_history": _selectedConditions.isEmpty
            ? null
            : _selectedConditions.join(", "),
        "parent_ids": [widget.parentId],
      });

      final uri = Uri.parse("$kBackendBaseUrl/children");
      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (!mounted) return;

      if (response.statusCode == 201 || response.statusCode == 200) {
        _openRootHome(context);
      } else {
        String message = "Error ${response.statusCode}: ${response.reasonPhrase}";
        try {
          final data = jsonDecode(response.body) as Map<String, dynamic>;
          message = data["detail"]?.toString() ?? message;
        } catch (_) {}
        _showError(message);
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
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
                        style: const TextStyle(
                          color: Color(0xFFB8D4FF),
                          fontSize: 16,
                        ),
                        decoration: InputDecoration(
                          hintText: "Emma Johnson",
                          hintStyle: const TextStyle(
                            color: Colors.white38,
                          ),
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
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                                      : DateFormat('d MMM yyyy').format(_selectedDob!),
                                  style: TextStyle(
                                    color: _selectedDob == null ? Colors.white38 : c.textSecondary,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              Icon(Icons.calendar_today, size: 18, color: c.textSecondary),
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
                          _buildConditionChip("Premature birth"),
                          _buildConditionChip("Febrile seizures"),
                          _buildConditionChip("Diabetese"),
                          _buildConditionChip("Other")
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
                          child: const Text(
                            "Create profile",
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

  Widget _buildConditionChip(String label) {
    final c = AppColors.of(context);
    final isSelected = _selectedConditions.contains(label);
    return GestureDetector(
      onTap: () => _toggleCondition(label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFB8D4FF) : c.cardBackground,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : c.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

}
