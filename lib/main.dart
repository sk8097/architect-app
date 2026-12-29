import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/app_state.dart';
import 'screens/home_screen.dart';
import 'screens/project_info_screen.dart';
import 'screens/site_screen.dart';
import 'screens/building_screen.dart';
import 'screens/program_screen.dart';
import 'screens/result_screen.dart';
import 'screens/advanced_result_screen.dart';
import 'utils/theme.dart';

void main() {
  runApp(const ArchitectApp());
}

class ArchitectApp extends StatelessWidget {
  const ArchitectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: MaterialApp(
        title: 'Architect',
        theme: AppTheme.darkTheme,
        debugShowCheckedModeBanner: false,
        home: const MainScreen(),
      ),
    );
  }
}

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        return Scaffold(
          appBar: AppBar(
            leading: Container(
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.accent, width: 2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Center(
                child: Text(
                  'A',
                  style: TextStyle(
                    color: AppTheme.accent,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
            title: RichText(
              text: const TextSpan(
                children: [
                  TextSpan(
                    text: 'Architect ',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  TextSpan(
                    text: '· Plan Generator',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text(
                    _getStepText(state.currentStep),
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: _buildScreen(state.currentStep),
          bottomNavigationBar: state.currentStep > 0
              ? _buildBottomNav(context, state)
              : null,
        );
      },
    );
  }

  String _getStepText(int step) {
    const steps = [
      'Step 1/6 — Sub-category',
      'Step 2/6 — Project',
      'Step 3/6 — Site & bye-laws',
      'Step 4/6 — Building',
      'Step 5/6 — Program',
      'Step 6/6 — Result',
    ];
    return steps[step];
  }

  Widget _buildScreen(int step) {
    switch (step) {
      case 0:
        return const HomeScreen();
      case 1:
        return const ProjectInfoScreen();
      case 2:
        return const SiteScreen();
      case 3:
        return const BuildingScreen();
      case 4:
        return const ProgramScreen();
      case 5:
        return const AdvancedResultScreen();
      default:
        return const HomeScreen();
    }
  }

  Widget _buildBottomNav(BuildContext context, AppState state) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xEE12141A),
        border: Border(
          top: BorderSide(color: AppTheme.lineDark),
        ),
      ),
      padding: const EdgeInsets.all(10),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: state.currentStep > 0 ? state.previousStep : null,
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text('Back'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: state.currentStep < 5 ? state.nextStep : null,
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: Text(state.currentStep < 5 ? 'Next' : 'Generate'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
