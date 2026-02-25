import "package:feverdream_frontend/home.dart";
import "package:feverdream_frontend/pages/add_child_profile_screen.dart";
import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";

class OnboardingPage extends StatefulWidget {
  final String userId;

  const OnboardingPage({super.key, required this.userId});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _currentPage = 0;

  static const _steps = [
    _OnboardingStep(
      icon: Icons.celebration_outlined,
      title: "Welcome to FeverDream!",
      description:
          "Your all-in-one companion for monitoring your child's health. "
          "Let's take a quick tour of what you can do.",
    ),
    _OnboardingStep(
      icon: Icons.thermostat_outlined,
      title: "Fever Monitoring",
      description:
          "Track your child's temperature over time with smart alerts. "
          "Connect a sensor for continuous, hands-free monitoring while they rest.",
    ),
    _OnboardingStep(
      icon: Icons.help_outline,
      title: "Help & Guidance",
      description:
          "Access trusted medical guidance and practical tips "
          "to help you care for your child when they're feeling unwell.",
    ),
    _OnboardingStep(
      icon: Icons.chat_outlined,
      title: "AI Chatbot",
      description:
          "Have questions? Chat with our AI assistant for quick, "
          "advice based on your child's symptoms and history.",
    ),
  ];

  void _goToHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => HomeScreen()),
      (route) => false,
    );
  }

  void _addChild() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => AddChildProfileScreen(userId: widget.userId),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isLastStep = _currentPage == _steps.length;

    return Scaffold(
      backgroundColor: c.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _goToHome,
                child: Text(
                  "Skip",
                  style: TextStyle(color: c.textSecondary, fontSize: 16),
                ),
              ),
            ),

            // Pages
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _currentPage = i),
                children: [
                  // Feature steps
                  ..._steps.map(
                    (step) => _FeatureSlide(
                      icon: step.icon,
                      title: step.title,
                      description: step.description,
                    ),
                  ),
                  // Final step — Add Child
                  _AddChildSlide(onAddChild: _addChild),
                ],
              ),
            ),

            // Dots + Next button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(
                children: [
                  // Dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _steps.length + 1,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _currentPage ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _currentPage
                              ? c.accentPink
                              : c.textSecondary.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Next / Get Started button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: isLastStep
                          ? _addChild
                          : () => _controller.nextPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              ),
                      style: FilledButton.styleFrom(
                        backgroundColor: c.buttonPink,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        isLastStep ? "Add Your Child" : "Next",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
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
}

// ── Data class ──────────────────────────────────────────────

class _OnboardingStep {
  final IconData icon;
  final String title;
  final String description;

  const _OnboardingStep({
    required this.icon,
    required this.title,
    required this.description,
  });
}

// ── Feature slide widget ────────────────────────────────────

class _FeatureSlide extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _FeatureSlide({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: c.accentPink),
          const SizedBox(height: 32),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: c.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Final "Add Child" slide ─────────────────────────────────

class _AddChildSlide extends StatelessWidget {
  final VoidCallback onAddChild;

  const _AddChildSlide({required this.onAddChild});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.child_care, size: 80, color: c.accentPink),
          const SizedBox(height: 32),
          Text(
            "Add Your Child",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "To get the most out of FeverDream, add your child's profile. "
            "This lets you track their temperature, view personalised "
            "guidance, and keep their health history in one place.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: c.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
