import 'package:feverdream_frontend/pages/add_sensor_screen.dart';
import 'package:feverdream_frontend/widgets/chartPainter.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      // Using CustomScrollView for the collapsing AppBar effect
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text("Home", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 40)),
            centerTitle: false,
            actions: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.notifications_outlined),
              ),
              const SizedBox(width: 8),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // 1. Primary Status Card
                _buildStatusCard(context),
                
                const SizedBox(height: 24),
                
                // 2. Sensor 1 Section Header
                Text(
                  "Sensor 1",
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                
                // 3. Chart Card
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                         Row(
                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                           children: [
                             Text("Temperature History", style: textTheme.labelLarge),
                             Icon(Icons.show_chart, color: colorScheme.primary),
                           ],
                         ),
                         const SizedBox(height: 24),
                         SizedBox(
                           height: 180,
                           width: double.infinity,
                           child: CustomPaint(
                             painter: ChartPainter(colorScheme: colorScheme),
                           ),
                         ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // 4. Sensor 2 Placeholder (List Tile style)
                Text(
                  "Other Devices",
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  elevation: 0,
                  color: colorScheme.surfaceContainerHighest,
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colorScheme.primary,
                      child: Icon(Icons.water_drop_outlined, color: colorScheme.onPrimary),
                    ),
                    title: const Text("Sensor 2"),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: (){},
                  ),
                ),
                
                // Extra padding for scrolling past FAB
                const SizedBox(height: 100),
              ]),
            ),
          ),
        ],
      ),
      
      // Material 3 FAB floating above the Navigation Bar
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const AddSensorScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      
      // Modern Navigation Bar (Pill shape indicators)
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (int index) {},
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
          NavigationDestination(
            icon: Icon(Icons.question_mark_rounded),
            selectedIcon: Icon(Icons.question_answer_rounded),
            label: "Help"
          )
        ],
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      color: colorScheme.primaryContainer, // Material You "Tonal" Card
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.surface.withOpacity(0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.thermostat, 
                size: 32, 
                color: colorScheme.onPrimaryContainer
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // dit zou een lijst van sensors kunnen worden die op elkaar stacken misschien?
                  Text(
                    "Sensor 1",
                    style: textTheme.labelLarge?.copyWith(
                      color: colorScheme.onPrimaryContainer.withOpacity(0.7)
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "38°C",
                    style: textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    children: [
                      _buildChip(context, Icons.access_time, "20m ago"),
                      _buildChip(context, Icons.battery_5_bar, "85%"),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChip(BuildContext context, IconData icon, String label) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: colorScheme.onPrimaryContainer),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: colorScheme.onPrimaryContainer,
          ),
        ),
      ],
    );
  }
}

