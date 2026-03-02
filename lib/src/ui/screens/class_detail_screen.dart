import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../routes.dart';
import 'material_detail_screen.dart';

class ClassDetailScreen extends StatefulWidget {
  final String classId;
  const ClassDetailScreen({super.key, required this.classId});

  @override
  State<ClassDetailScreen> createState() => _ClassDetailScreenState();
}

class _ClassDetailScreenState extends State<ClassDetailScreen> with SingleTickerProviderStateMixin {
  late final TabController _tab;

  final _postCtrl = TextEditingController();
  bool _announcement = true;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
    // Rebuild when tab changes so FAB updates per tab.
    _tab.addListener(() {
      if (!mounted) return;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tab.dispose();
    _postCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;

    final c = st.findClassById(widget.classId);
    if (c == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Kelas')),
        body: const Center(child: Text('Kelas tidak ditemukan')),
      );
    }

    final isTeacherOwner = st.role == Role.guru && c.teacherEmail == st.biodata.email.trim();
    final banner = LinearGradient(colors: [scheme.primary, scheme.tertiary]);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 190,
            backgroundColor: scheme.surface,
            foregroundColor: scheme.onSurface,
            title: Text(c.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            actions: [
              IconButton(
                tooltip: 'Copy kode kelas',
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: c.code));
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kode kelas disalin ✅')));
                },
                icon: const Icon(Icons.copy_rounded),
              ),
              PopupMenuButton<String>(
                onSelected: (v) async {
                  if (v == 'leave') {
                    await st.leaveClass(c.id);
                    if (!mounted) return;
                    Navigator.pop(context);
                  } else if (v == 'delete') {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Hapus kelas?'),
                        content: Text('Kelas "${c.title}" akan dihapus beserta postingan & tugas (demo).'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
                          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
                        ],
                      ),
                    );
                    if (ok == true) {
                      await st.deleteClass(c.id);
                      if (!mounted) return;
                      Navigator.pop(context);
                    }
                  }
                },
                itemBuilder: (_) => [
                  if (st.role == Role.siswa) const PopupMenuItem(value: 'leave', child: Text('Keluar kelas')),
                  if (isTeacherOwner) const PopupMenuItem(value: 'delete', child: Text('Hapus kelas')),
                ],
              ),
              const SizedBox(width: 6),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(gradient: banner),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 54, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 6),
                        Text('Guru: ${c.teacherName}', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                        const Spacer(),
                        Row(
                          children: [
                            _BannerChip(icon: Icons.key_rounded, label: 'Kode: ${c.code}'),
                            const SizedBox(width: 8),
                            _BannerChip(icon: Icons.menu_book_rounded, label: '${c.totalMapel} mapel'),
                            const SizedBox(width: 8),
                            _BannerChip(icon: Icons.groups_rounded, label: '${c.studentEmails.length} siswa'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(56),
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                color: scheme.surface,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: scheme.surfaceContainerHighest.withOpacity(0.65),
                    border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
                  ),
                  child: TabBar(
                    controller: _tab,
                    dividerColor: Colors.transparent,
                    indicator: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: scheme.surface,
                      border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
                    ),
                    labelColor: scheme.onSurface,
                    unselectedLabelColor: scheme.onSurfaceVariant,
                    tabs: const [
                      Tab(text: 'Stream'),
                      Tab(text: 'Tugas'),
                      Tab(text: 'Anggota'),
                      Tab(text: 'Nilai'),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverFillRemaining(
            child: TabBarView(
              controller: _tab,
              children: [
                _StreamTab(
                  classId: c.id,
                  postCtrl: _postCtrl,
                  announcement: _announcement,
                  canAnnounce: st.role == Role.guru,
                  onToggleAnnouncement: (v) => setState(() => _announcement = v),
                ),
                _ClassworkTab(classId: c.id),
                _MembersTab(classId: c.id),
                _GradesTab(classId: c.id),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _buildFab(context, st, c),
    );
  }

  Widget? _buildFab(BuildContext context, AppState st, ClassRoom c) {
    final idx = _tab.index;
    // FAB per tab (Google Classroom-ish)
    if (idx == 0) {
      // Stream: teacher can announce quickly
      if (st.role == Role.guru) {
        return FloatingActionButton.extended(
          onPressed: () => _showQuickPost(context, classId: c.id, isAnnouncement: true),
          icon: const Icon(Icons.campaign_rounded),
          label: const Text('Pengumuman'),
        );
      }
      return null;
    }
    if (idx == 1) {
      if (st.role == Role.guru) {
        return FloatingActionButton.extended(
          onPressed: () => _showCreateAssignment(context, classId: c.id),
          icon: const Icon(Icons.add_task_rounded),
          label: const Text('Buat Tugas'),
        );
      }
      return null;
    }
    return null;
  }

  Future<void> _showQuickPost(BuildContext context, {required String classId, required bool isAnnouncement}) async {
    final ctrl = TextEditingController();
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) {
        final scheme = Theme.of(ctx).colorScheme;
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(isAnnouncement ? 'Buat Pengumuman' : 'Buat Post', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: ctrl,
                    maxLines: 5,
                    decoration: InputDecoration(
                      hintText: isAnnouncement ? 'Tulis pengumuman...' : 'Tulis sesuatu...',
                      filled: true,
                      fillColor: scheme.surfaceContainerHighest.withOpacity(0.5),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () async {
                        await context.read<AppState>().addPost(classId: classId, content: ctrl.text, isAnnouncement: isAnnouncement);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      icon: const Icon(Icons.send_rounded),
                      label: const Text('Kirim'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showCreateAssignment(BuildContext context, {required String classId}) async {
    final title = TextEditingController();
    final desc = TextEditingController();
    final points = TextEditingController(text: '100');
    DateTime due = DateTime.now().add(const Duration(days: 7));

    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
              child: StatefulBuilder(builder: (ctx, setLocal) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Buat Tugas', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                    const SizedBox(height: 10),
                    TextField(controller: title, decoration: const InputDecoration(labelText: 'Judul tugas')),
                    const SizedBox(height: 10),
                    TextField(controller: desc, maxLines: 3, decoration: const InputDecoration(labelText: 'Deskripsi')),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: points,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Poin'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: ctx,
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now().add(const Duration(days: 365)),
                                initialDate: due,
                              );
                              if (picked != null) setLocal(() => due = DateTime(picked.year, picked.month, picked.day, 23, 59));
                            },
                            icon: const Icon(Icons.event_rounded),
                            label: Text('Deadline: ${due.day}/${due.month}/${due.year}'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () async {
                          await context.read<AppState>().createAssignment(
                                classId: classId,
                                title: title.text,
                                description: desc.text,
                                dueAt: due,
                                points: int.tryParse(points.text) ?? 100,
                              );
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        icon: const Icon(Icons.save_rounded),
                        label: const Text('Simpan'),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        );
      },
    );
  }
}

class _BannerChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _BannerChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: Colors.white.withOpacity(0.16),
        border: Border.all(color: Colors.white.withOpacity(0.20)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
        ],
      ),
    );
  }
}

// ====================== Stream ======================

class _StreamTab extends StatelessWidget {
  final String classId;
  final TextEditingController postCtrl;
  final bool announcement;
  final bool canAnnounce;
  final ValueChanged<bool> onToggleAnnouncement;

  const _StreamTab({
    required this.classId,
    required this.postCtrl,
    required this.announcement,
    required this.canAnnounce,
    required this.onToggleAnnouncement,
  });

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;
    final list = st.postsForClass(classId);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
              color: scheme.surfaceContainerHighest.withOpacity(0.35),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(child: Text('Tulis sesuatu untuk kelas…', style: TextStyle(fontWeight: FontWeight.w900))),
                    if (canAnnounce)
                      FilterChip(
                        selected: announcement,
                        label: const Text('Pengumuman'),
                        onSelected: onToggleAnnouncement,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: postCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Contoh: Hari ini kita bahas Bab 1 ya…'),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () async {
                      await context.read<AppState>().addPost(classId: classId, content: postCtrl.text, isAnnouncement: announcement && canAnnounce);
                      postCtrl.clear();
                    },
                    icon: const Icon(Icons.send_rounded),
                    label: const Text('Kirim'),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? Center(child: Text('Belum ada postingan.', style: TextStyle(color: scheme.onSurfaceVariant)))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: list.length,
                  itemBuilder: (context, i) => _PostCard(p: list[i]),
                ),
        ),
      ],
    );
  }
}

class _PostCard extends StatelessWidget {
  final ClassPost p;
  const _PostCard({required this.p});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
        color: p.isAnnouncement ? scheme.primary.withOpacity(0.08) : scheme.surface,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            child: Text(p.authorName.isNotEmpty ? p.authorName[0].toUpperCase() : '?'),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(p.authorName, style: const TextStyle(fontWeight: FontWeight.w900))),
                    if (p.isAnnouncement)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          color: scheme.primary.withOpacity(0.16),
                        ),
                        child: Text('Pengumuman', style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w900, fontSize: 12)),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text('${p.createdAt}', style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
                const SizedBox(height: 10),
                Text(p.content, style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ====================== Classwork ======================

class _ClassworkTab extends StatelessWidget {
  final String classId;
  const _ClassworkTab({required this.classId});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;

    final tasks = st.assignmentsForClass(classId);
    final c = st.findClassById(classId)!;
    final subjects = c.subjects;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Materi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: scheme.onSurface)),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: subjects
                .map((s) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _SubjectChip(subject: s),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(height: 10),
        ...st.materialsForClass(classId).take(6).map((m) => _MaterialRow(item: m)),
        const SizedBox(height: 18),
        Text('Tugas', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: scheme.onSurface)),
        const SizedBox(height: 10),
        if (tasks.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
            ),
            child: Text('Belum ada tugas.', style: TextStyle(color: scheme.onSurfaceVariant)),
          )
        else
          ...tasks.map((a) => _AssignmentCard(a: a)),
        const SizedBox(height: 80),
      ],
    );
  }
}

class _SubjectChip extends StatefulWidget {
  final String subject;
  const _SubjectChip({required this.subject});

  @override
  State<_SubjectChip> createState() => _SubjectChipState();
}

class _SubjectChipState extends State<_SubjectChip> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 180));
    _c.forward(from: 0);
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
      scale: Tween<double>(begin: 0.96, end: 1.0).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutBack)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: scheme.surfaceContainerHighest.withOpacity(0.5),
          border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
        ),
        child: Row(
          children: [
            Icon(Icons.book_rounded, size: 16, color: scheme.primary),
            const SizedBox(width: 6),
            Text(widget.subject, style: const TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

class _MaterialRow extends StatelessWidget {
  final MaterialItem item;
  const _MaterialRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.menu_book_rounded, color: scheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 2),
                Text('${item.subject} • ${item.type}', style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text('${item.progress}%', style: const TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(width: 6),
          Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
        ],
      ),
    );
  }
}

class _AssignmentCard extends StatelessWidget {
  final Assignment a;
  const _AssignmentCard({required this.a});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;

    final mySub = st.mySubmissionFor(a.id);
    final status = st.role == Role.guru
        ? '${st.submissionsForAssignment(a.id).length} terkumpul'
        : (mySub == null ? 'Belum dikumpulkan' : (mySub.grade == null ? 'Terkumpul • Belum dinilai' : 'Nilai: ${mySub.grade}/${a.points}'));

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
        color: scheme.surface,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => _openAssignment(context, st, a),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: scheme.surfaceContainerHighest.withOpacity(0.7),
                ),
                child: Icon(Icons.assignment_rounded, color: scheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.title, style: const TextStyle(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    Text('Deadline: ${a.dueAt.day}/${a.dueAt.month}/${a.dueAt.year} • ${a.points} poin',
                        style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
                    const SizedBox(height: 8),
                    Text(status, style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openAssignment(BuildContext context, AppState st, Assignment a) async {
    final scheme = Theme.of(context).colorScheme;

    if (st.role == Role.siswa) {
      final ctrl = TextEditingController(text: st.mySubmissionFor(a.id)?.content ?? '');
      await showModalBottomSheet(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (ctx) {
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                    const SizedBox(height: 6),
                    Text(a.description.isEmpty ? 'Tidak ada deskripsi.' : a.description, style: TextStyle(color: scheme.onSurfaceVariant)),
                    const SizedBox(height: 10),
                    TextField(
                      controller: ctrl,
                      maxLines: 4,
                      decoration: const InputDecoration(labelText: 'Jawaban / Link (demo)', hintText: 'contoh: https://drive.google.com/...'),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () async {
                          try {
                            await context.read<AppState>().submitAssignment(assignmentId: a.id, content: ctrl.text);
                            if (ctx.mounted) Navigator.pop(ctx);
                          } catch (e) {
                            if (!ctx.mounted) return;
                            ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
                          }
                        },
                        icon: const Icon(Icons.upload_rounded),
                        label: const Text('Kumpulkan'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    } else {
      // teacher: view submissions & grade
      final subs = st.submissionsForAssignment(a.id);
      await showModalBottomSheet(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (ctx) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('Kumpulan • ${a.title}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18))),
                      Text('${subs.length} siswa', style: TextStyle(color: scheme.onSurfaceVariant)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: subs.isEmpty
                        ? Center(child: Text('Belum ada yang mengumpulkan.', style: TextStyle(color: scheme.onSurfaceVariant)))
                        : ListView.builder(
                            itemCount: subs.length,
                            itemBuilder: (context, i) => _SubmissionTile(sub: subs[i], points: a.points),
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }
  }
}

class _SubmissionTile extends StatelessWidget {
  final Submission sub;
  final int points;
  const _SubmissionTile({required this.sub, required this.points});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          CircleAvatar(child: Text(sub.studentName.isNotEmpty ? sub.studentName[0].toUpperCase() : 'S')),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sub.studentName, style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 2),
                Text(sub.content, style: TextStyle(color: scheme.onSurfaceVariant), maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 10),
          FilledButton.tonal(
            onPressed: () => _grade(context),
            child: Text(sub.grade == null ? 'Nilai' : '${sub.grade}/$points'),
          ),
        ],
      ),
    );
  }

  Future<void> _grade(BuildContext context) async {
    final gCtrl = TextEditingController(text: sub.grade?.toString() ?? '');
    final fCtrl = TextEditingController(text: sub.feedback ?? '');
    final scheme = Theme.of(context).colorScheme;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Beri Nilai'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${sub.studentName} • ${sub.studentEmail}', style: TextStyle(color: scheme.onSurfaceVariant)),
            const SizedBox(height: 10),
            TextField(
              controller: gCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Nilai (0-$points)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: fCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Feedback (opsional)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            onPressed: () async {
              final grade = int.tryParse(gCtrl.text.trim()) ?? 0;
              await context.read<AppState>().gradeSubmission(submissionId: sub.id, grade: grade, feedback: fCtrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}

// ====================== Members ======================

class _MembersTab extends StatelessWidget {
  final String classId;
  const _MembersTab({required this.classId});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;
    final c = st.findClassById(classId)!;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Guru', style: TextStyle(fontWeight: FontWeight.w900, color: scheme.onSurface)),
        const SizedBox(height: 10),
        _MemberTile(name: c.teacherName, email: c.teacherEmail, role: 'Guru'),
        const SizedBox(height: 16),
        Text('Siswa', style: TextStyle(fontWeight: FontWeight.w900, color: scheme.onSurface)),
        const SizedBox(height: 10),
        if (c.studentEmails.isEmpty)
          Text('Belum ada siswa.', style: TextStyle(color: scheme.onSurfaceVariant))
        else
          ...c.studentEmails.map((e) => _MemberTile(name: e.split('@').first, email: e, role: 'Siswa')),
      ],
    );
  }
}

class _MemberTile extends StatelessWidget {
  final String name;
  final String email;
  final String role;
  const _MemberTile({required this.name, required this.email, required this.role});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          CircleAvatar(child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?')),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 2),
                Text(email, style: TextStyle(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: scheme.surfaceContainerHighest.withOpacity(0.5),
              border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
            ),
            child: Text(role, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
          )
        ],
      ),
    );
  }
}

// ====================== Grades ======================

class _GradesTab extends StatelessWidget {
  final String classId;
  const _GradesTab({required this.classId});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;

    final tasks = st.assignmentsForClass(classId);
    if (tasks.isEmpty) {
      return Center(child: Text('Belum ada tugas untuk dinilai.', style: TextStyle(color: scheme.onSurfaceVariant)));
    }

    if (st.role == Role.siswa) {
      final myEmail = st.biodata.email.trim();
      final rows = <_GradeRow>[];
      for (final a in tasks) {
        final sub = st.submissions.where((s) => s.assignmentId == a.id && s.studentEmail == myEmail).toList();
        final s = sub.isEmpty ? null : sub.first;
        rows.add(_GradeRow(title: a.title, gradeText: s?.grade == null ? '-' : '${s!.grade}/${a.points}', feedback: s?.feedback));
      }
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Nilai Kamu', style: TextStyle(fontWeight: FontWeight.w900, color: scheme.onSurface)),
          const SizedBox(height: 10),
          ...rows.map((r) => _GradeTile(row: r)),
        ],
      );
    }

    // teacher gradebook summary
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Rekap Nilai', style: TextStyle(fontWeight: FontWeight.w900, color: scheme.onSurface)),
        const SizedBox(height: 10),
        ...tasks.map((a) {
          final subs = st.submissionsForAssignment(a.id);
          final graded = subs.where((s) => s.grade != null).length;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
            ),
            child: Row(
              children: [
                Icon(Icons.assignment_rounded, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.title, style: const TextStyle(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 4),
                      Text('Terkumpul: ${subs.length} • Dinilai: $graded', style: TextStyle(color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
                Text('${a.points}', style: const TextStyle(fontWeight: FontWeight.w900)),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _GradeRow {
  final String title;
  final String gradeText;
  final String? feedback;
  _GradeRow({required this.title, required this.gradeText, this.feedback});
}

class _GradeTile extends StatelessWidget {
  final _GradeRow row;
  const _GradeTile({required this.row});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.grade_rounded, color: scheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(row.title, style: const TextStyle(fontWeight: FontWeight.w900)),
                if ((row.feedback ?? '').isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(row.feedback!, style: TextStyle(color: scheme.onSurfaceVariant)),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: scheme.surfaceContainerHighest.withOpacity(0.55),
              border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
            ),
            child: Text(row.gradeText, style: const TextStyle(fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }
}
