import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../state/app_state.dart';

class QuizTab extends StatefulWidget {
  const QuizTab({super.key});

  @override
  State<QuizTab> createState() => _QuizTabState();
}

class _QuizTabState extends State<QuizTab> {
  final _qCtrl = TextEditingController();
  final _a1 = TextEditingController();
  final _a2 = TextEditingController();
  final _a3 = TextEditingController();
  final _a4 = TextEditingController();
  int _correct = 1;

  String? _classId;

  @override
  void dispose() {
    _qCtrl.dispose();
    _a1.dispose();
    _a2.dispose();
    _a3.dispose();
    _a4.dispose();
    super.dispose();
  }

  void _syncFromState(AppState st) {
    final id = _classId;
    if (id == null) return;
    st.ensureQuizSeed(id);
    _qCtrl.text = st.quizQuestionByClass[id] ?? 'Apa hasil 2 + 3?';
    final opts = st.quizOptionsByClass[id] ?? ['4', '5', '6', '8'];
    _a1.text = opts.isNotEmpty ? opts[0] : '';
    _a2.text = opts.length > 1 ? opts[1] : '';
    _a3.text = opts.length > 2 ? opts[2] : '';
    _a4.text = opts.length > 3 ? opts[3] : '';
    _correct = st.quizCorrectIndexByClass[id] ?? 1;
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;

    final myClasses = st.myClasses;
    _classId ??= myClasses.isNotEmpty ? myClasses.first.id : null;

    if (_classId != null) {
      _syncFromState(st);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _HeaderCard(
          title: 'Live Quiz',
          subtitle: st.role == Role.guru
              ? 'Mulai quiz di kelas untuk latihan realtime.'
              : 'Jawab quiz yang sedang aktif. Nilai muncul realtime.',
        ),
        const SizedBox(height: 12),
        if (myClasses.isEmpty)
          _EmptyHint(
            icon: Icons.class_outlined,
            text: st.role == Role.guru ? 'Buat kelas dulu di tab Kelas.' : 'Gabung kelas dulu di tab Kelas.',
          )
        else ...[
          DropdownButtonFormField<String>(
            value: _classId!,
            items: myClasses.map((c) => DropdownMenuItem(value: c.id, child: Text(c.title))).toList(),
            onChanged: (v) => setState(() => _classId = v),
            decoration: const InputDecoration(labelText: 'Pilih Kelas'),
          ),
          const SizedBox(height: 12),
          if (st.role == Role.guru)
            _TeacherQuizPanel(
              classId: _classId!,
              qCtrl: _qCtrl,
              a1: _a1,
              a2: _a2,
              a3: _a3,
              a4: _a4,
              correct: _correct,
              onCorrectChanged: (i) => setState(() => _correct = i),
            )
          else
            _StudentQuizPanel(classId: _classId!),
          const SizedBox(height: 14),
          _ResultsCard(classId: _classId!),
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
          Icon(Icons.quiz_rounded, color: scheme.primary),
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

class _TeacherQuizPanel extends StatelessWidget {
  final String classId;
  final TextEditingController qCtrl;
  final TextEditingController a1;
  final TextEditingController a2;
  final TextEditingController a3;
  final TextEditingController a4;
  final int correct;
  final ValueChanged<int> onCorrectChanged;

  const _TeacherQuizPanel({
    required this.classId,
    required this.qCtrl,
    required this.a1,
    required this.a2,
    required this.a3,
    required this.a4,
    required this.correct,
    required this.onCorrectChanged,
  });

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final active = st.quizActiveByClass[classId] ?? false;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Panel Guru', style: TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            TextField(controller: qCtrl, decoration: const InputDecoration(labelText: 'Pertanyaan')),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: TextField(controller: a1, decoration: const InputDecoration(labelText: 'Opsi A'))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: a2, decoration: const InputDecoration(labelText: 'Opsi B'))),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: TextField(controller: a3, decoration: const InputDecoration(labelText: 'Opsi C'))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: a4, decoration: const InputDecoration(labelText: 'Opsi D'))),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<int>(
              value: correct,
              items: const [
                DropdownMenuItem(value: 0, child: Text('Jawaban benar: A')),
                DropdownMenuItem(value: 1, child: Text('Jawaban benar: B')),
                DropdownMenuItem(value: 2, child: Text('Jawaban benar: C')),
                DropdownMenuItem(value: 3, child: Text('Jawaban benar: D')),
              ],
              onChanged: (v) => onCorrectChanged(v ?? 1),
              decoration: const InputDecoration(labelText: 'Kunci Jawaban'),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: active
                  ? FilledButton.tonalIcon(
                      onPressed: () => context.read<AppState>().endQuiz(classId),
                      icon: const Icon(Icons.stop_circle_rounded),
                      label: const Text('Akhiri Quiz'),
                    )
                  : FilledButton.icon(
                      onPressed: () => context.read<AppState>().startQuiz(
                            classId,
                            question: qCtrl.text,
                            options: [a1.text, a2.text, a3.text, a4.text],
                            correctIndex: correct,
                          ),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Mulai Quiz'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StudentQuizPanel extends StatelessWidget {
  final String classId;
  const _StudentQuizPanel({required this.classId});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    st.ensureQuizSeed(classId);

    final active = st.quizActiveByClass[classId] ?? false;
    final q = st.quizQuestionByClass[classId] ?? '';
    final opts = st.quizOptionsByClass[classId] ?? const [];

    if (!active) {
      return _EmptyHint(icon: Icons.hourglass_empty_rounded, text: 'Quiz belum aktif. Tunggu guru memulai quiz.');
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Quiz Aktif', style: TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Text(q, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            ...List.generate(
              opts.length,
              (i) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonal(
                    onPressed: () => context.read<AppState>().submitQuizAnswer(classId, i),
                    child: Text(opts[i]),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultsCard extends StatelessWidget {
  final String classId;
  const _ResultsCard({required this.classId});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    st.ensureQuizSeed(classId);

    final scheme = Theme.of(context).colorScheme;
    final res = st.quizResultsByClass[classId] ?? const [];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Hasil Realtime', style: TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            if (res.isEmpty)
              Text('Belum ada jawaban.', style: TextStyle(color: scheme.onSurfaceVariant))
            else
              ...res.take(10).map((r) => ListTile(
                    dense: true,
                    leading: Icon((r['correct'] ?? false) ? Icons.check_circle_rounded : Icons.cancel_rounded,
                        color: (r['correct'] ?? false) ? Colors.green : Colors.red),
                    title: Text('${r['name'] ?? '-'} • ${r['answer'] ?? '-'}'),
                    subtitle: Text((r['at'] ?? '').toString(), style: TextStyle(color: scheme.onSurfaceVariant)),
                  )),
          ],
        ),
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
