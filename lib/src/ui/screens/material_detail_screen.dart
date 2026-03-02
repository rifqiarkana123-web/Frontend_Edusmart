import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';

class MaterialDetailArgs {
  final String materialId;
  MaterialDetailArgs({required this.materialId});
}

class MaterialDetailScreen extends StatefulWidget {
  const MaterialDetailScreen({super.key, required this.args});
  final MaterialDetailArgs args;

  @override
  State<MaterialDetailScreen> createState() => _MaterialDetailScreenState();
}

class _MaterialDetailScreenState extends State<MaterialDetailScreen> with SingleTickerProviderStateMixin {
  late final TabController _tab;
  final _discussionCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    final st = context.read<AppState>();
    _noteCtrl.text = st.notesByMaterial[widget.args.materialId] ?? '';
  }

  @override
  void dispose() {
    _tab.dispose();
    _discussionCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;
    final m = st.materials.firstWhere((x) => x.id == widget.args.materialId);

    final discussions = st.discussionsByMaterial[widget.args.materialId] ?? const <String>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(m.title),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(text: 'Konten'),
            Tab(text: 'Diskusi'),
            Tab(text: 'Catatan'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                      const SizedBox(height: 6),
                      Text('${m.subject} • ${m.type}', style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      Text(
                        'Ini adalah konten demo. Di implementasi asli, bagian ini bisa menampilkan PDF/slide/video.',
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(value: m.progress / 100.0, minHeight: 10),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Aksesibilitas', style: TextStyle(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 6),
                      Text(
                        st.accMode == AccessibilityMode.visual
                            ? 'Visual Mode: fokus subtitle/chat untuk tunarungu.'
                            : 'Audio & Readability: text-to-speech + keterbacaan untuk tunanetra/disleksia.',
                        style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Diskusi
          Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: discussions.length + 1,
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            'Diskusi kelas real-time (demo). Cocok untuk siswa pemalu/tunarungu menggunakan chat.',
                            style: TextStyle(color: scheme.onSurfaceVariant),
                          ),
                        ),
                      );
                    }
                    final msg = discussions[i - 1];
                    return Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(msg, style: const TextStyle(fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _discussionCtrl,
                        decoration: const InputDecoration(hintText: 'Tulis pertanyaan / komentar...'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: () async {
                        final t = _discussionCtrl.text.trim();
                        if (t.isEmpty) return;
                        _discussionCtrl.clear();
                        await st.addDiscussion(widget.args.materialId, t);
                      },
                      icon: const Icon(Icons.send_rounded),
                      label: const Text('Kirim'),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Catatan
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Editor Catatan', style: TextStyle(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _noteCtrl,
                        maxLines: 10,
                        decoration: const InputDecoration(hintText: 'Tulis poin-poin penting di sini...'),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              onPressed: () => st.saveNote(widget.args.materialId, _noteCtrl.text),
                              child: const Text('Simpan'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => setState(() => _noteCtrl.text = ''),
                              child: const Text('Bersihkan'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('*Rekaman suara belum diaktifkan (UI dulu).', style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
