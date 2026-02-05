import 'package:flutter/material.dart';

enum AddSensorStep { start, scanning, naming }

class AddSensorScreen extends StatefulWidget {
  const AddSensorScreen({super.key});

  @override
  State<AddSensorScreen> createState() => _AddSensorScreenState();
}

class _AddSensorScreenState extends State<AddSensorScreen> {
  // 1. We track the state of the screen

  // Controller to read the text input
  final TextEditingController _nameController = TextEditingController();

  // Keeps track of the step in the setup process
  AddSensorStep _currentStep = AddSensorStep.start;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // Logic to go from "Start" -> "Scanning" -> "Naming"
  void _startScanning() async {
    setState(() {
      _currentStep = AddSensorStep.scanning;
    });

    // Simulate 2 seconds of scanning
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() {
      // Transition to the naming screen
      _currentStep = AddSensorStep.naming;
      _nameController.text = "Sensor Name"; // Pre-fill example
    });
  }

  // Logic to go from "Naming" -> "Finish"
  void _finishSetup() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Saved as '${_nameController.text}'")),
    );
    Navigator.of(context).pop(); // Return to home
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    //final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
      ),
      // 4. We switch the body content based on the state
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: _buildCurrentView(context)
        ),
      ),
    );
  }

  // View 1: The Form (From your first screenshot)
  Widget _buildInitialView(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          "Add New Sensor",
          textAlign: TextAlign.center,
          style: textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        const Spacer(flex: 1),
        
        // Icon
        Center(
          child: Container(
            height: 160,
            width: 160,
            decoration: BoxDecoration(
              color: colorScheme.secondaryContainer.withOpacity(0.4),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.accessibility_new_rounded,
              size: 80,
              color: colorScheme.onSecondaryContainer,
            ),
          ),
        ),
        
        const SizedBox(height: 32),
        
        Text(
          "Make sure the wrist band is turned on and ready to pair.",
          textAlign: TextAlign.center,
          style: textTheme.bodyLarge?.copyWith(
            color: colorScheme.onSurface,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "When done, press the Pair button below.",
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),

        const Spacer(flex: 2),
        
        // Pair Button
        SizedBox(
          height: 56,
          child: FilledButton(
            onPressed: _startScanning, // Call the function that sets state
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              textStyle: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text("Pair"),
          ),
        ),
      ],
    );
  }

  // View 2: The Loading State (From your second screenshot)
  Widget _buildLoadingView(BuildContext context) {
  final colorScheme = Theme.of(context).colorScheme;
  final textTheme = Theme.of(context).textTheme;

  return Column(
    // 1. Remove MainAxisAlignment.center so the column starts from the top
    crossAxisAlignment: CrossAxisAlignment.stretch, 
    children: [
      // 2. The Title stays at the top, matching the previous screen
      Text(
        "Add New Sensor",
        textAlign: TextAlign.center,
        style: textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: colorScheme.onSurface,
        ),
      ),
      
      // 3. This Spacer pushes everything below it to the middle
      const Spacer(),
      
      // 4. The Loading Content
      Column(
        children: [
          SizedBox(
            height: 60,
            width: 60,
            child: CircularProgressIndicator(
              strokeWidth: 6,
              backgroundColor: colorScheme.surfaceContainerHighest,
              color: colorScheme.primary,
              strokeCap: StrokeCap.round,
            ),
          ),
          const SizedBox(height: 32),
          Text(
            "Looking for nearby sensors...",
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      
      // 5. This Spacer balances the bottom, keeping the content centered vertically
      const Spacer(),
    ],
  );
}

Widget _buildCurrentView(BuildContext context) {
  switch (_currentStep) {
    case AddSensorStep.start:
      return _buildInitialView(context);
    case AddSensorStep.scanning:
      return _buildLoadingView(context);
    case AddSensorStep.naming:
      return _buildNamingView(context);
  }
}

Widget _buildNamingView(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          "Add New Sensor",
          textAlign: TextAlign.center,
          style: textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 40),
        
        // "Sensor Found" Text
        Align(
          alignment: Alignment.centerLeft,
          child: Text.rich(
            TextSpan(
              text: "SENSOR #X892 ",
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
              children: [
                TextSpan(
                  text: "found",
                  style: TextStyle(
                    fontWeight: FontWeight.normal,
                    color: colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        
        // Input Field
        Text(
          "Sensor Name",
          style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _nameController,
          decoration: InputDecoration(
            hintText: "e.g. Master Bedroom",
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: colorScheme.surface,
          ),
        ),
        
        const Spacer(),
        
        // Buttons Row
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 56,
                child: OutlinedButton(
                  onPressed: _reset, // "Try Again" resets to start
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text("Try Again"),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: SizedBox(
                height: 56,
                child: FilledButton(
                  onPressed: _finishSetup, // "Continue" saves and exits
                  style: FilledButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text("Continue"),
                ),
              ),
            ),
          ],
        ),
      ],
    );
    
  }
  void _reset() {
    setState(() {
      _currentStep = AddSensorStep.start;
      _nameController.clear();
    });
  }
}