import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../state/app_state.dart';
import '../../routes.dart';
import '../material_detail_screen.dart';

class ExploreTab extends StatelessWidget {
  const ExploreTab({super.key});

  static const _subjects = ['Matematika', 'Bahasa', 'IPA', 'IPS', 'Umum'];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;

    final recommended = (state.materials.toList()..sort((a, b) => b.progress.compareTo(a.progress))).take(6).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Jelajahi Materi', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                const SizedBox(height: 4),
                Text(
                  'Cari materi, lalu buka untuk diskusi & catatan di dalam halaman Materi.',
                  style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded),
                    hintText: "Cari: contoh 'pecahan', 'bahasa', 'IPA'...",
                  ),
                  onChanged: (q) {
                    // demo: simple filter by title (client-side) would be heavier; we keep UI only
                    // Optional: implement later
                  },
                ),
                const SizedBox(height: 12),
                Text('Kategori cepat:', style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: <Widget>[
                    ..._subjects.map<Widget>(
                      (s) => _PeekChip(
                        label: s,
                        selected: state.activeSubjectFilter == s,
                        onTap: () => context.read<AppState>().toggleSubjectFilter(s),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        // reset filter
                        if (state.activeSubjectFilter != null) {
                          context.read<AppState>().toggleSubjectFilter(state.activeSubjectFilter!);
                        }
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Reset'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (recommended.isNotEmpty) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Rekomendasi untukmu', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  const SizedBox(height: 6),
                  Text('Lanjutkan materi yang sudah kamu mulai.', style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 170,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: recommended.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, i) => _MaterialPreviewCard(
                        item: recommended[i],
                        onOpen: () {
                          context.read<AppState>().openMaterial(recommended[i]);
                          Navigator.of(context).pushNamed(
                            Routes.materialDetail,
                            arguments: MaterialDetailArgs(materialId: recommended[i].id),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        const Text('Daftar Materi', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        const SizedBox(height: 10),
        ...state.filteredMaterials.map((m) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _MaterialCard(
                item: m,
                onOpen: () {
                  context.read<AppState>().openMaterial(m);
                  Navigator.of(context).pushNamed(
                    Routes.materialDetail,
                    arguments: MaterialDetailArgs(materialId: m.id),
                  );
                },
              ),
            )),
        if (state.filteredMaterials.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text('Tidak ada materi untuk filter ini.', style: TextStyle(color: scheme.onSurfaceVariant)),
          ),
      ],
    );
  }
}

class _PeekChip extends StatelessWidget {
  const _PeekChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AnimatedScale(
      scale: selected ? 1.03 : 1.0,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected ? scheme.primary : scheme.outlineVariant),
            color: selected ? scheme.primaryContainer.withOpacity(0.65) : scheme.surfaceContainerHighest.withOpacity(0.25),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: scheme.primary.withOpacity(0.20),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    )
                  ]
                : [],
          ),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
      ),
    );
  }
}

class _MaterialCard extends StatelessWidget {
  const _MaterialCard({required this.item, required this.onOpen});
  final MaterialItem item;
  final VoidCallback onOpen;

  IconData _iconFor(String subject) {
    switch (subject) {
      case 'Matematika':
        return Icons.functions_rounded;
      case 'Bahasa':
        return Icons.edit_rounded;
      case 'IPA':
        return Icons.science_rounded;
      case 'IPS':
        return Icons.public_rounded;
      default:
        return Icons.menu_book_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _Pressable(
      onTap: onOpen,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      scheme.primary.withOpacity(0.22),
                      scheme.tertiary.withOpacity(0.16),
                      scheme.secondary.withOpacity(0.10),
                    ],
                  ),
                ),
                child: Icon(_iconFor(item.subject), color: scheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w900))),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: scheme.outlineVariant),
                            color: scheme.surface.withOpacity(0.6),
                          ),
                          child: Text(item.type, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(item.subject, style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(value: item.progress / 100.0, minHeight: 8),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text('${item.progress}%', style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _MaterialPreviewCard extends StatelessWidget {
  const _MaterialPreviewCard({required this.item, required this.onOpen});
  final MaterialItem item;
  final VoidCallback onOpen;

  IconData _iconFor(String subject) {
    switch (subject) {
      case 'Matematika':
        return Icons.functions_rounded;
      case 'Bahasa':
        return Icons.edit_rounded;
      case 'IPA':
        return Icons.science_rounded;
      case 'IPS':
        return Icons.public_rounded;
      default:
        return Icons.menu_book_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _Pressable(
      onTap: onOpen,
      child: Container(
        width: 260,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: scheme.outlineVariant),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              scheme.primaryContainer.withOpacity(0.55),
              scheme.surface.withOpacity(0.55),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: scheme.surface.withOpacity(0.65),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Icon(_iconFor(item.subject), color: scheme.primary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 2),
                      Text(item.subject, style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(value: item.progress / 100.0, minHeight: 8),
                  ),
                ),
                const SizedBox(width: 10),
                Text('${item.progress}%', style: const TextStyle(fontWeight: FontWeight.w900)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: scheme.surface.withOpacity(0.7),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Text(item.type, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                ),
                const Spacer(),
                const Icon(Icons.arrow_forward_rounded),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Pressable extends StatefulWidget {
  const _Pressable({required this.child, required this.onTap});
  final Widget child;
  final VoidCallback onTap;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: _down ? 0.985 : 1,
        child: widget.child,
      ),
    );
  }
}
