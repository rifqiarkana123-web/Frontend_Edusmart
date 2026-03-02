import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../state/app_state.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;

    final name = state.biodata.name.isEmpty ? (state.role == Role.guru ? 'Guru' : 'Siswa') : state.biodata.name;

    final myClasses = state.myClasses;
    final myMaterials = myClasses.expand((c) => state.materialsForClass(c.id)).toList();

    final completed = myMaterials.where((m) => m.progress >= 100).length;
    final avgProgress = myMaterials.isEmpty
        ? 0
        : (myMaterials.map((m) => m.progress).reduce((a, b) => a + b) / myMaterials.length).round();

    final next = myMaterials.isEmpty
        ? null
        : (myMaterials.toList()..sort((a, b) => a.progress.compareTo(b.progress))).first;

    final totalStudents = state.classes.expand((c) => c.studentEmails).toSet().length;
    final totalClasses = state.classes.length;
    final totalAssignments = state.assignments.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _HeroCard(
          name: name,
          role: state.role,
          scheme: scheme,
          avgProgress: avgProgress,
          nextTitle: next?.title,
          classCount: myClasses.length,
        ),
        const SizedBox(height: 12),
        _QuickActions(
          onGoClasses: () => context.read<AppState>().setTabIndex(1),
          onGoAttendance: () => context.read<AppState>().setTabIndex(2),
          onGoQuiz: () => context.read<AppState>().setTabIndex(3),
          onGoProfile: () => context.read<AppState>().setTabIndex(4),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: _StatCard(title: 'Total Kelas', value: totalClasses, icon: Icons.class_rounded, subtitle: 'semua kelas')),
            const SizedBox(width: 12),
            Expanded(child: _StatCard(title: 'Total Siswa', value: totalStudents, icon: Icons.groups_rounded, subtitle: 'terdaftar (demo)')),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _StatCard(title: 'Materi', value: myMaterials.length, icon: Icons.menu_book_rounded, subtitle: 'di kelasmu')),
            const SizedBox(width: 12),
            Expanded(child: _StatCard(title: 'Tugas', value: totalAssignments, icon: Icons.assignment_rounded, subtitle: 'classwork')),
          ],
        ),
        const SizedBox(height: 12),
        _SectionTitle(title: 'Notifikasi', subtitle: 'ringkas & penting'),
        const SizedBox(height: 8),
        if (state.notifications.isEmpty)
          _EmptyHint(icon: Icons.notifications_off_rounded, text: 'Belum ada notifikasi.')
        else
          ...state.notifications.take(5).map((n) => _NotificationTile(n: n)),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
            color: scheme.surfaceContainerHighest.withOpacity(0.5),
          ),
          child: Row(
            children: [
              Icon(Icons.accessibility_new_rounded, color: scheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  state.accMode == AccessibilityMode.visual
                      ? 'Mode Visual aktif: cocok untuk kelas dengan subtitle & chat.'
                      : 'Mode Audio & Readability aktif: teks lebih besar untuk readability.',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  final String name;
  final Role role;
  final ColorScheme scheme;
  final int avgProgress;
  final String? nextTitle;
  final int classCount;

  const _HeroCard({
    required this.name,
    required this.role,
    required this.scheme,
    required this.avgProgress,
    required this.nextTitle,
    required this.classCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        color: scheme.primaryContainer,
        border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Halo, $name 👋', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(
            role == Role.guru
                ? 'Kelola kelas, posting pengumuman, buat tugas, dan nilai siswa.'
                : 'Pantau materi, kerjakan tugas, dan cek nilai langsung di kelas.',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _MiniStat(label: 'Kelas', value: '$classCount', icon: Icons.class_rounded),
              const SizedBox(width: 10),
              _MiniStat(label: 'Progress', value: '$avgProgress%', icon: Icons.track_changes_rounded),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: Colors.white.withOpacity(0.14),
              border: Border.all(color: Colors.white.withOpacity(0.18)),
            ),
            child: Row(
              children: [
                const Icon(Icons.play_circle_fill_rounded, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    nextTitle == null ? 'Ayo mulai dengan bergabung / membuat kelas.' : 'Lanjutkan: $nextTitle',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _MiniStat({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Colors.white.withOpacity(0.14),
          border: Border.all(color: Colors.white.withOpacity(0.18)),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
                Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            )
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final VoidCallback onGoClasses;
  final VoidCallback onGoAttendance;
  final VoidCallback onGoQuiz;
  final VoidCallback onGoProfile;

  const _QuickActions({
    required this.onGoClasses,
    required this.onGoAttendance,
    required this.onGoQuiz,
    required this.onGoProfile,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          Expanded(child: _QuickButton(icon: Icons.class_rounded, label: 'Kelas', onTap: onGoClasses)),
          Expanded(child: _QuickButton(icon: Icons.how_to_reg_rounded, label: 'Absensi', onTap: onGoAttendance)),
          Expanded(child: _QuickButton(icon: Icons.quiz_rounded, label: 'Quiz', onTap: onGoQuiz)),
          Expanded(child: _QuickButton(icon: Icons.person_rounded, label: 'Profil', onTap: onGoProfile)),
        ],
      ),
    );
  }
}

class _QuickButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: scheme.surfaceContainerHighest.withOpacity(0.6),
                border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
              ),
              child: Icon(icon, color: scheme.primary),
            ),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final int value;
  final IconData icon;
  final String subtitle;

  const _StatCard({required this.title, required this.value, required this.icon, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: scheme.surface,
        border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: scheme.surfaceContainerHighest.withOpacity(0.7),
            ),
            child: Icon(icon, color: scheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                TweenAnimationBuilder<int>(
                  tween: IntTween(begin: 0, end: value),
                  duration: const Duration(milliseconds: 900),
                  builder: (context, v, _) => Text('$v', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                ),
                Text(subtitle, style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  const _SectionTitle({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900))),
        Text(subtitle, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
      ],
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationItem n;
  const _NotificationTile({required this.n});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
        color: scheme.surfaceContainerHighest.withOpacity(0.35),
      ),
      child: Row(
        children: [
          Icon(Icons.notifications_rounded, color: scheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(n.title, style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 2),
                Text(n.body, style: TextStyle(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  final IconData icon;
  final String text;
  const _EmptyHint({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          Icon(icon, color: scheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: TextStyle(color: scheme.onSurfaceVariant))),
        ],
      ),
    );
  }
}
