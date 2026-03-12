import 'dart:convert';

import 'package:feverdream_frontend/models/parent_profile.dart';
import 'package:feverdream_frontend/pages/add_existing_child_screen.dart';
import 'package:feverdream_frontend/pages/create_new_child_screen.dart';
import 'package:feverdream_frontend/widgets/app_scaffold.dart';
import 'package:feverdream_frontend/home.dart';
import 'package:feverdream_frontend/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:feverdream_frontend/config/api_config.dart';
import 'package:http/http.dart' as http;

/// Helper to navigate back to root home
void _openRootHome(BuildContext context, {int index = 0}) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => HomeScreen()),
    (route) => false,
  );
}

class AddChildProfileScreen extends StatefulWidget {
  // Firebase UID
  final String userId;

  const AddChildProfileScreen({
    super.key,
    required this.userId,
  });

  @override
  State<AddChildProfileScreen> createState() => _AddChildProfileScreenState();
}

class _AddChildProfileScreenState extends State<AddChildProfileScreen> {
  bool _loadingParent = true;
  int? _parentId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadParentId();
  }

  Future<void> _loadParentId() async {
    setState(() {
      _loadingParent = true;
      _error = null;
    });

    try {
      final uri =
          Uri.parse("$kBackendBaseUrl/parents/profile/${widget.userId}");
      final resp = await http.get(uri);
      // Success state
      if (resp.statusCode == 200) {
        final raw = jsonDecode(resp.body);
        if (raw is! Map<String, dynamic>) {
          setState(() {
            _error = "Unexpected response format";
            _loadingParent = false;
          });
          return;
        }
        final profile = ParentProfile.fromJson(raw);
        setState(() {
          _parentId = profile.id;
          _loadingParent = false;
        });
      } else if (resp.statusCode == 404) {
        // No parent profile yet
        setState(() {
          _parentId = null;
          _error =
              "Profile not yet created. Please complete your parent profile first.";
          _loadingParent = false;
        });
      } else {
        // Other unknown errors
        setState(() {
          _error =
              "Error ${resp.statusCode}: ${resp.reasonPhrase ?? 'Unknown error'}";
          _loadingParent = false;
        });
      }
    } catch (e) {
      // Fail-safe
      setState(() {
        _error = "Could not load parent profile: $e";
        _loadingParent = false;
      });
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    final bool buttonsDisabled =
        _loadingParent || _parentId == null || _error != null;

    return AppScaffoldWithNav(
      selectedIndex: 0,
      onDestinationSelected: (i) => _openRootHome(context, index: i),
      body: SafeArea(
        child: Column(
          children: [
            // Header with back button
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: c.headerBackground,
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: c.textPrimary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Text(
                    "Add Child Profile",
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  if (_loadingParent)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
            ),

            if (_error != null)
              Container(
                width: double.infinity,
                color: Colors.red.withOpacity(0.1),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _loadParentId,
                      child: const Text(
                        "Retry",
                        style: TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    Center(
                      child: Text(
                        "Add Child Profile",
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Add Existing Child Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFB8D4FF),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding:
                              const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: buttonsDisabled
                            ? null
                            : () {
                                if (_parentId == null) {
                                  _showError(
                                      "No parent profile found. Please complete your profile first.");
                                  return;
                                }
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => AddExistingChildScreen(
                                      parentId: _parentId!,
                                    ),
                                  ),
                                );
                              },
                        child: const Text(
                          "Add Existing Child",
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Create New Child Profile Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: c.buttonPink,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding:
                              const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: buttonsDisabled
                            ? null
                            : () {
                                if (_parentId == null) {
                                  _showError(
                                      "No parent profile found. Please complete your profile first.");
                                  return;
                                }
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => CreateNewChildScreen(
                                      parentId: _parentId!,
                                    ),
                                  ),
                                );
                              },
                        child: const Text(
                          "Create New Child Profile",
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Option 1 explanation
                    Text(
                      "Option 1: Add Existing Child",
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Select this option if your child already has a profile within the app. "
                      "You can easily link their existing information to your account.",
                      style: TextStyle(
                        color: c.textSecondary,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Option 2 explanation
                    Text(
                      "Option 2: Create New Profile",
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Choose this option to set up a new profile for your child. "
                      "You'll be asked to enter details such as name, date of birth, and medical history.",
                      style: TextStyle(
                        color: c.textSecondary,
                        fontSize: 13,
                      ),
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
