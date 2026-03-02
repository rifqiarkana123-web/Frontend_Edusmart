import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../routes.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _obscure = true;
  bool _keepSignIn = true;
  Role _role = Role.siswa;
  AccessibilityMode _accMode = AccessibilityMode.visual;

  @override
  void initState() {
    super.initState();
    final st = context.read<AppState>();
    _nameCtrl.text = st.biodata.name;
    _emailCtrl.text = st.biodata.email;
    _keepSignIn = st.keepSignedIn;
    _role = st.role;
    _accMode = st.accMode;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // demo validation
    if (_emailCtrl.text.trim().isEmpty || _passCtrl.text.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email & Password wajib diisi (demo).')));
      return;
    }
    try {
      await context.read<AppState>().login(
            name: _nameCtrl.text,
            email: _emailCtrl.text,
            password: _passCtrl.text,
            role: _role,
            keepSignedIn: _keepSignIn,
            accMode: _accMode,
          );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(Routes.shell, (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final w = MediaQuery.of(context).size.width;
    final isPhone = w < 520;

    return Scaffold(
      // NOTE (mobile): AppBar title + actions mudah overflow di layar HP.
      // Kita buat responsif: judul pakai Expanded + ellipsis, dan actions disederhanakan.
      appBar: AppBar(
        titleSpacing: 12,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(colors: [scheme.primary, scheme.tertiary]),
              ),
              child: const Center(
                child: Text('ES', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text('EduSmart', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w800)),
                  Text(
                    'Inclusive Hybrid Learning Platform',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
        ),
        // Di HP, actions yang banyak bikin overflow. Jadi kita hide dulu.
        actions: const [SizedBox(width: 8)],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Masuk', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      _RoleToggle(
                        value: _role,
                        onChanged: (r) => setState(() => _role = r),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _nameCtrl,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(labelText: 'Nama', hintText: 'contoh: Rifqi'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(labelText: 'Email', hintText: 'nama@gmail.com'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _passCtrl,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          labelText: 'Password',
                          hintText: '••••••••',
                          suffixIcon: IconButton(
                            tooltip: _obscure ? 'Tampilkan password' : 'Sembunyikan password',
                            onPressed: () => setState(() => _obscure = !_obscure),
                            icon: Icon(_obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _AccessibilityCard(
                        value: _accMode,
                        onChanged: (m) => setState(() => _accMode = m),
                      ),
                      const SizedBox(height: 10),
                      CheckboxListTile(
                        value: _keepSignIn,
                        onChanged: (v) => setState(() => _keepSignIn = v ?? true),
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Keep sign in'),
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _submit,
                          child: const Text('Masuk'),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Belum punya akun?'),
                          TextButton(
                            onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.register),
                            child: const Text('Buat akun baru'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '*Demo lokal (data disimpan di device). Password hanya untuk demo.',
                        style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleToggle extends StatelessWidget {
  const _RoleToggle({required this.value, required this.onChanged});
  final Role value;
  final ValueChanged<Role> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        _pill(
          context,
          label: 'Siswa',
          selected: value == Role.siswa,
          onTap: () => onChanged(Role.siswa),
          color: scheme.primary,
        ),
        const SizedBox(width: 10),
        _pill(
          context,
          label: 'Guru',
          selected: value == Role.guru,
          onTap: () => onChanged(Role.guru),
          color: scheme.secondary,
        ),
      ],
    );
  }

  Widget _pill(BuildContext context, {required String label, required bool selected, required VoidCallback onTap, required Color color}) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: selected ? color.withOpacity(0.18) : scheme.surfaceContainerHighest.withOpacity(0.35),
          border: Border.all(color: selected ? color : scheme.outlineVariant),
        ),
        child: Text(
          label,
          style: TextStyle(fontWeight: FontWeight.w700, color: selected ? color : scheme.onSurface),
        ),
      ),
    );
  }
}

class _AccessibilityCard extends StatelessWidget {
  const _AccessibilityCard({required this.value, required this.onChanged});
  final AccessibilityMode value;
  final ValueChanged<AccessibilityMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Aksesibilitas', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(
              'Pilih sekali saat login. Bisa diubah di menu Profil.',
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            _radioTile(
              context,
              title: 'Visual Mode',
              subtitle: 'Normal + Tunarungu (subtitle/chat lebih menonjol).',
              selected: value == AccessibilityMode.visual,
              onTap: () => onChanged(AccessibilityMode.visual),
            ),
            const SizedBox(height: 10),
            _radioTile(
              context,
              title: 'Audio & Readability Mode',
              subtitle: 'Tunanetra + Disleksia (text-to-speech + keterbacaan).',
              selected: value == AccessibilityMode.audioReadability,
              onTap: () => onChanged(AccessibilityMode.audioReadability),
            ),
          ],
        ),
      ),
    );
  }

  Widget _radioTile(BuildContext context, {required String title, required String subtitle, required bool selected, required VoidCallback onTap}) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? scheme.primary : scheme.outlineVariant),
          color: selected ? scheme.primaryContainer.withOpacity(0.45) : scheme.surfaceContainerHighest.withOpacity(0.22),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(selected ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: scheme.primary),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
