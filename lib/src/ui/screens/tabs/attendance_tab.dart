import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../state/app_state.dart';

class AttendanceTab extends StatefulWidget {
  const AttendanceTab({super.key});

  @override
  State<AttendanceTab> createState() => _AttendanceTabState();
}

class _AttendanceTabState extends State<AttendanceTab> {
  final _codeCtrl = TextEditingController();
  String? _classId;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;

    final myClasses = st.myClasses;
    _classId ??= myClasses.isNotEmpty ? myClasses.first.id : null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _HeaderCard(
          title: 'Absensi Digital',
          subtitle: st.role == Role.guru
              ? 'Pilih kelas, generate kode, lalu siswa input kode.'
              : 'Pilih kelas, lalu masukkan kode absensi dari guru.',
        ),
        const SizedBox(height: 12),
        if (myClasses.isEmpty)
          _EmptyHint(
            icon: Icons.class_outlined,
            text: st.role == Role.guru ? 'Buat kelas dulu di tab Kelas.' : 'Gabung kelas dulu di tab Kelas.',
          )
        else ...[
          _ClassPicker(
            value: _classId!,
            items: myClasses,
            onChanged: (v) => setState(() => _classId = v),
          ),
          const SizedBox(height: 12),
          if (st.role == Role.guru)
            _TeacherPanel(classId: _classId!)
          else
            _StudentPanel(classId: _classId!, codeCtrl: _codeCtrl),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Riwayat Presensi', style: TextStyle(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Builder(builder: (context) {
                    final items = st.attendanceHistoryFor(_classId!);
                    if (items.isEmpty) {
                      return Text('Belum ada data presensi.', style: TextStyle(color: scheme.onSurfaceVariant));
                    }
                    return Column(
                      children: items
                          .take(12)
                          .map((e) => ListTile(
                                dense: true,
                                leading: const Icon(Icons.check_circle_rounded),
                                title: Text(e.split(' • ').length > 1 ? e.split(' • ')[1] : e),
                                subtitle: Text(e.split(' • ').first, style: TextStyle(color: scheme.onSurfaceVariant)),
                              ))
                          .toList(),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final String title;
  final String subtitle;
  const _HeaderCard({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
        color: scheme.surfaceContainerHighest.withOpacity(0.35),
      ),
      child: Row(
        children: [
          Icon(Icons.how_to_reg_rounded, color: scheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                const SizedBox(height: 4),
                Text(subtitle, style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _ClassPicker extends StatelessWidget {
  final String value;
  final List<ClassRoom> items;
  final ValueChanged<String> onChanged;
  const _ClassPicker({required this.value, required this.items, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      items: items.map((c) => DropdownMenuItem(value: c.id, child: Text(c.title))).toList(),
      onChanged: (v) => onChanged(v!),
      decoration: const InputDecoration(labelText: 'Pilih Kelas'),
    );
  }
}

class _TeacherPanel extends StatelessWidget {
  final String classId;
  const _TeacherPanel({required this.classId});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final code = st.attendanceCodeFor(classId);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Kode Hari Ini', style: TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.35)),
                    ),
                    child: Center(
                      child: Text(code, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 2)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filledTonal(
                  tooltip: 'Generate baru',
                  onPressed: () async {
                    await context.read<AppState>().regenerateAttendanceCode(classId);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kode absensi diperbarui ✅')));
                  },
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text('Siswa memasukkan kode ini untuk presensi.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

class _StudentPanel extends StatelessWidget {
  final String classId;
  final TextEditingController codeCtrl;
  const _StudentPanel({required this.classId, required this.codeCtrl});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Masukkan Kode', style: TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            TextField(
              controller: codeCtrl,
              decoration: const InputDecoration(labelText: 'Kode absensi', hintText: 'contoh: ABCD12'),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(context),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _submit(context),
                icon: const Icon(Icons.check_rounded),
                label: const Text('Presensi'),
              ),
            ),
            const SizedBox(height: 10),
            Text('Tips: pastikan kelas yang dipilih benar.', style: TextStyle(color: scheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }

  Future<void> _submit(BuildContext context) async {
    final code = codeCtrl.text.trim();
    if (code.isEmpty) return;
    final ok = await context.read<AppState>().submitAttendance(classId, code);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? 'Presensi berhasil ✅' : 'Kode salah ❌'), behavior: SnackBarBehavior.floating),
    );
    if (ok) codeCtrl.clear();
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          Icon(icon, color: scheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: TextStyle(color: scheme.onSurfaceVariant))),
        ],
      ),
    );
  }
}
