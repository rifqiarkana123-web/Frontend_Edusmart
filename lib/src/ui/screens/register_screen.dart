import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../routes.dart';
import '../widgets/top_settings_actions.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _obscure = true;
  bool _keepSignIn = true;
  Role _role = Role.siswa;
  AccessibilityMode _accMode = AccessibilityMode.visual;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_emailCtrl.text.trim().isEmpty || _passCtrl.text.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email & Password wajib diisi.')));
      return;
    }
    try {
      await context.read<AppState>().register(
            name: _nameCtrl.text,
            email: _emailCtrl.text,
            password: _passCtrl.text,
            role: _role,
            keepSignedIn: _keepSignIn,
            accMode: _accMode,
          );
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(Routes.shell);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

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
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('EduSmart', style: TextStyle(fontWeight: FontWeight.w800)),
                Text('Buat akun baru', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
              ],
            ),
          ],
        ),
        actions: const [TopSettingsActions(), SizedBox(width: 8)],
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Register', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      _RoleToggle(
                        value: _role,
                        onChanged: (r) => setState(() => _role = r),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _nameCtrl,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(labelText: 'Nama', hintText: 'Nama lengkap'),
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
                          child: const Text('Buat Akun'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Sudah punya akun?'),
                          TextButton(
                            onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.login),
                            child: const Text('Login'),
                          ),
                        ],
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
  final Role value;
  final ValueChanged<Role> onChanged;
  const _RoleToggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ChoiceChip(
            selected: value == Role.siswa,
            label: const Text('Siswa'),
            onSelected: (_) => onChanged(Role.siswa),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ChoiceChip(
            selected: value == Role.guru,
            label: const Text('Guru'),
            onSelected: (_) => onChanged(Role.guru),
          ),
        ),
      ],
    );
  }
}

class _AccessibilityCard extends StatelessWidget {
  final AccessibilityMode value;
  final ValueChanged<AccessibilityMode> onChanged;
  const _AccessibilityCard({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Mode Aksesibilitas', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          _AccOption(
            title: 'Visual Mode',
            subtitle: 'Normal + Tunarungu (subtitle & chat)',
            icon: Icons.visibility_rounded,
            selected: value == AccessibilityMode.visual,
            onTap: () => onChanged(AccessibilityMode.visual),
          ),
          const SizedBox(height: 10),
          _AccOption(
            title: 'Audio & Readability',
            subtitle: 'Tunanetra + Disleksia (TTS + readability)',
            icon: Icons.volume_up_rounded,
            selected: value == AccessibilityMode.audioReadability,
            onTap: () => onChanged(AccessibilityMode.audioReadability),
          ),
        ],
      ),
    );
  }
}

class _AccOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _AccOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? cs.primary : cs.outlineVariant.withOpacity(0.35), width: selected ? 1.4 : 1),
          color: selected ? cs.primary.withOpacity(0.10) : Colors.transparent,
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: selected ? cs.primary.withOpacity(0.16) : cs.surfaceContainerHighest,
              ),
              child: Icon(icon, color: selected ? cs.primary : cs.onSurfaceVariant),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(selected ? Icons.check_circle_rounded : Icons.circle_outlined, color: selected ? cs.primary : cs.outlineVariant),
          ],
        ),
      ),
    );
  }
}
