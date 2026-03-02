import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../routes.dart';
import '../widgets/top_settings_actions.dart';
import 'tabs/home_tab.dart';
import 'tabs/class_tab.dart';
import 'tabs/attendance_tab.dart';
import 'tabs/quiz_tab.dart';
import 'tabs/profile_tab.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  void _openMoreSheet(BuildContext context) {
    final state = context.read<AppState>();
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Pengaturan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                ListTile(
                  leading: Icon(state.accMode == AccessibilityMode.visual ? Icons.visibility_rounded : Icons.record_voice_over_rounded),
                  title: const Text('Mode Aksesibilitas'),
                  subtitle: Text(state.accMode == AccessibilityMode.visual ? 'Visual' : 'Audio & Readability'),
                  trailing: Switch(
                    value: state.accMode == AccessibilityMode.audioReadability,
                    onChanged: (v) => state.setAccessibilityMode(v ? AccessibilityMode.audioReadability : AccessibilityMode.visual),
                  ),
                ),
                ListTile(
                  leading: Icon(state.isDarkMode ? Icons.nightlight_round : Icons.light_mode_rounded),
                  title: const Text('Tema'),
                  subtitle: Text(state.isDarkMode ? 'Dark' : 'Light'),
                  trailing: Switch(
                    value: state.isDarkMode,
                    onChanged: (v) => state.setDarkMode(v),
                  ),
                ),
                const SizedBox(height: 6),
                const Text('Gaya UI', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ThemeVariant.values.map((v) {
                    final selected = v == state.themeVariant;
                    final label = () {
                      switch (v) {
                        case ThemeVariant.playful:
                          return 'Playful';
                        case ThemeVariant.corporate:
                          return 'Corporate';
                        case ThemeVariant.futuristic:
                          return 'Futuristic';
                        case ThemeVariant.modern:
                        default:
                          return 'Modern';
                      }
                    }();
                    return ChoiceChip(
                      label: Text(label),
                      selected: selected,
                      onSelected: (_) => state.setThemeVariant(v),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                // Tombol login/logout dipindahkan ke menu Profil.
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;
    final isNarrow = MediaQuery.of(context).size.width < 420;

    // If not logged in, bounce to login
    if (!state.isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed(Routes.login);
      });
    }

    final pages = const [
      HomeTab(),
      ClassTab(),
      AttendanceTab(),
      QuizTab(),
      ProfileTab(),
    ];

    final titles = ['Beranda', 'Kelas', 'Absensi', 'Live Quiz', 'Profil'];

    final index = state.tabIndex.clamp(0, pages.length - 1);

    // Text scaling is handled globally in app.dart using MediaQuery.textScaler.
    return Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(colors: [scheme.primary, scheme.tertiary]),
                ),
                child: const Center(child: Text('ES', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titles[index], style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text(
                    state.role == Role.guru ? 'Mode Guru' : 'Mode Siswa',
                    style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
          actions: isNarrow
              ? [
                  // Compact actions to avoid overflow on small screens
                  IconButton(
                    tooltip: state.accMode == AccessibilityMode.visual ? 'Visual mode' : 'Audio mode',
                    onPressed: () => context.read<AppState>().setAccessibilityMode(
                          state.accMode == AccessibilityMode.visual ? AccessibilityMode.audioReadability : AccessibilityMode.visual,
                        ),
                    icon: Icon(state.accMode == AccessibilityMode.visual ? Icons.visibility_rounded : Icons.record_voice_over_rounded),
                  ),
                  IconButton(
                    tooltip: 'Pengaturan',
                    onPressed: () => _openMoreSheet(context),
                    icon: const Icon(Icons.more_vert_rounded),
                  ),
                  const SizedBox(width: 4),
                ]
              : [
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: _AccModeChip(mode: state.accMode),
                  ),
                  const TopSettingsActions(),
                  const SizedBox(width: 8),
                ],
        ),
        body: SafeArea(
          child: IndexedStack(
            index: index,
            children: pages,
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) => context.read<AppState>().setTabIndex(i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Beranda'),
            NavigationDestination(icon: Icon(Icons.class_rounded), label: 'Kelas'),
            NavigationDestination(icon: Icon(Icons.qr_code_scanner_rounded), label: 'Absensi'),
            NavigationDestination(icon: Icon(Icons.bolt_rounded), label: 'Quiz'),
            NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profil'),
          ],
        ),
      );
  }
}

class _AccModeChip extends StatelessWidget {
  const _AccModeChip({required this.mode});
  final AccessibilityMode mode;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isVisual = mode == AccessibilityMode.visual;
    final icon = isVisual ? Icons.visibility_rounded : Icons.record_voice_over_rounded;
    final label = isVisual ? 'Visual' : 'Audio';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: scheme.primaryContainer.withOpacity(0.55),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: scheme.primary),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
