import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../state/app_state.dart';
import '../../routes.dart';
import '../material_detail_screen.dart';

class ClassTab extends StatefulWidget {
  const ClassTab({super.key});

  @override
  State<ClassTab> createState() => _ClassTabState();
}

class _ClassTabState extends State<ClassTab> with SingleTickerProviderStateMixin {
  late final TabController _tab;
  final _joinCodeCtrl = TextEditingController();

  String? _subjectFilter; // for Materi tab

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    _joinCodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _showCreateClass(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final mapelCtrl = TextEditingController(text: '4');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buat Kelas'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Nama Kelas', hintText: 'contoh: XI RPL 1'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: mapelCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Jumlah Mapel', hintText: 'contoh: 4'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            onPressed: () async {
              try {
                final st = context.read<AppState>();
                final total = int.tryParse(mapelCtrl.text.trim()) ?? 4;
                final c = await st.createClass(title: titleCtrl.text, totalMapel: total);
                if (ctx.mounted) Navigator.pop(ctx);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Kelas "${c.title}" dibuat • Kode: ${c.code}'), behavior: SnackBarBehavior.floating),
                );
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
              }
            },
            child: const Text('Buat'),
          ),
        ],
      ),
    );
  }

  Future<void> _joinClass(BuildContext context) async {
    final code = _joinCodeCtrl.text.trim();
    if (code.isEmpty) return;
    try {
      final ok = await context.read<AppState>().joinClass(code: code);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? 'Berhasil masuk kelas ✅' : 'Kode kelas tidak ditemukan ❌'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      if (ok) _joinCodeCtrl.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;

    final myClasses = st.myClasses;
    final myMaterials = myClasses.expand((c) => st.materialsForClass(c.id, subject: _subjectFilter)).toList();

    final subjects = <String>{};
    for (final c in myClasses) {
      subjects.addAll(c.subjects);
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Row(
            children: [
              Expanded(
                child: Text('Kelas', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: scheme.onSurface)),
              ),
              if (st.role == Role.guru)
                FilledButton.icon(
                  onPressed: () => _showCreateClass(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Buat'),
                )
              else
                SizedBox(
                  width: 150,
                  child: TextField(
                    controller: _joinCodeCtrl,
                    decoration: InputDecoration(
                      hintText: 'Kode kelas',
                      isDense: true,
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.login_rounded),
                        tooltip: 'Gabung',
                        onPressed: () => _joinClass(context),
                      ),
                    ),
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _joinClass(context),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: scheme.surfaceContainerHighest.withOpacity(0.65),
              border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
            ),
            child: TabBar(
              controller: _tab,
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: scheme.surface,
                border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
              ),
              dividerColor: Colors.transparent,
              labelColor: scheme.onSurface,
              unselectedLabelColor: scheme.onSurfaceVariant,
              tabs: const [
                Tab(text: 'Kelas'),
                Tab(text: 'Materi'),
              ],
            ),
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tab,
            children: [
              _ClassesView(classes: myClasses),
              _MaterialsView(
                subjects: subjects.toList()..sort(),
                selected: _subjectFilter,
                onSelect: (s) => setState(() => _subjectFilter = s),
                items: myMaterials,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ClassesView extends StatelessWidget {
  final List<ClassRoom> classes;
  const _ClassesView({required this.classes});

  @override
  Widget build(BuildContext context) {
    if (classes.isEmpty) {
      final st = context.watch<AppState>();
      final scheme = Theme.of(context).colorScheme;
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
            ),
            child: Column(
              children: [
                Icon(Icons.class_outlined, size: 42, color: scheme.onSurfaceVariant),
                const SizedBox(height: 10),
                Text(
                  st.role == Role.guru ? 'Belum ada kelas. Buat kelas pertama kamu.' : 'Belum bergabung kelas. Masukkan kode kelas.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: classes.length,
      itemBuilder: (context, i) {
        final c = classes[i];
        return _ClassCard(room: c);
      },
    );
  }
}

class _ClassCard extends StatelessWidget {
  final ClassRoom room;
  const _ClassCard({required this.room});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final st = context.watch<AppState>();
    final studentCount = room.studentEmails.length;

    final banner = LinearGradient(
      colors: [
        scheme.primary.withOpacity(0.9),
        scheme.tertiary.withOpacity(0.9),
      ],
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
        color: scheme.surface,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => Navigator.of(context).pushNamed(Routes.classDetail, arguments: room.id),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 88,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                gradient: banner,
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(room.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text('Guru: ${room.teacherName}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: Colors.white.withOpacity(0.18),
                        border: Border.all(color: Colors.white.withOpacity(0.22)),
                      ),
                      child: Text(room.code, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Row(
                children: [
                  _Pill(icon: Icons.menu_book_rounded, text: '${room.totalMapel} mapel'),
                  const SizedBox(width: 8),
                  _Pill(icon: Icons.groups_rounded, text: '$studentCount siswa'),
                  const Spacer(),
                  Icon(Icons.arrow_forward_rounded, color: scheme.onSurfaceVariant),
                ],
              ),
            ),
            if (st.role == Role.siswa)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: Text('Tap untuk melihat Stream, Tugas, Anggota, dan Nilai.',
                    style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
              ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Pill({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: scheme.surfaceContainerHighest.withOpacity(0.55),
        border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: scheme.primary),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
        ],
      ),
    );
  }
}

class _MaterialsView extends StatelessWidget {
  final List<String> subjects;
  final String? selected;
  final ValueChanged<String?> onSelect;
  final List<MaterialItem> items;

  const _MaterialsView({
    required this.subjects,
    required this.selected,
    required this.onSelect,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Filter Mapel', style: TextStyle(fontWeight: FontWeight.w900, color: scheme.onSurface)),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _PeekChip(
                label: 'Semua',
                selected: selected == null,
                onTap: () => onSelect(null),
              ),
              const SizedBox(width: 8),
              ...subjects.map((s) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _PeekChip(
                      label: s,
                      selected: selected == s,
                      onTap: () => onSelect(selected == s ? null : s),
                    ),
                  )),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text('Daftar Materi', style: TextStyle(fontWeight: FontWeight.w900, color: scheme.onSurface)),
        const SizedBox(height: 10),
        if (items.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
            ),
            child: Text('Belum ada materi untuk filter ini.', style: TextStyle(color: scheme.onSurfaceVariant)),
          )
        else
          ...items.map((m) => _MaterialCard(item: m)),
      ],
    );
  }
}

class _MaterialCard extends StatefulWidget {
  final MaterialItem item;
  const _MaterialCard({required this.item});

  @override
  State<_MaterialCard> createState() => _MaterialCardState();
}

class _MaterialCardState extends State<_MaterialCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedScale(
      scale: _pressed ? 0.98 : 1,
      duration: const Duration(milliseconds: 120),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: () {
          Navigator.of(context).pushNamed(
            Routes.materialDetail,
            arguments: MaterialDetailArgs(materialId: widget.item.id),
          );
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
            color: scheme.surface,
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: scheme.surfaceContainerHighest.withOpacity(0.7),
                ),
                child: Icon(_iconFor(widget.item.type), color: scheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.item.title, style: const TextStyle(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    Text('${widget.item.subject} • ${widget.item.type}', style: TextStyle(color: scheme.onSurfaceVariant)),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(value: widget.item.progress / 100.0, minHeight: 7),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text('${widget.item.progress}%', style: const TextStyle(fontWeight: FontWeight.w900)),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFor(String type) {
    switch (type.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf_rounded;
      case 'video':
        return Icons.play_circle_fill_rounded;
      case 'slide':
      default:
        return Icons.slideshow_rounded;
    }
  }
}

class _PeekChip extends StatefulWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _PeekChip({required this.label, required this.selected, required this.onTap});

  @override
  State<_PeekChip> createState() => _PeekChipState();
}

class _PeekChipState extends State<_PeekChip> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 160));
  }

  @override
  void didUpdateWidget(covariant _PeekChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && !oldWidget.selected) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ScaleTransition(
      scale: Tween<double>(begin: 1.0, end: 1.08).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutBack)),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: widget.selected ? scheme.primary.withOpacity(0.12) : scheme.surface,
            border: Border.all(color: widget.selected ? scheme.primary : scheme.outlineVariant.withOpacity(0.35)),
          ),
          child: Text(widget.label, style: TextStyle(fontWeight: FontWeight.w800, color: widget.selected ? scheme.primary : scheme.onSurface)),
        ),
      ),
    );
  }
}
