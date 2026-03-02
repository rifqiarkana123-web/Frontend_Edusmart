import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../state/app_state.dart';
import '../../routes.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  String _gender = '';
  bool _dirty = false;
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _nis;
  late final TextEditingController _kelas;
  late final TextEditingController _sekolah;
  late final TextEditingController _phone;
  late final TextEditingController _birth;
  late final TextEditingController _address;
  late final TextEditingController _bio;

  @override
  void initState() {
    super.initState();
    final b = context.read<AppState>().biodata;
    _name = TextEditingController(text: b.name);
    _email = TextEditingController(text: b.email);
    _nis = TextEditingController(text: b.nisNim);
    _kelas = TextEditingController(text: b.kelas);
    _sekolah = TextEditingController(text: b.sekolah);
    _phone = TextEditingController(text: b.phone);
    _birth = TextEditingController(text: b.birthDate);
    _address = TextEditingController(text: b.address);
    _bio = TextEditingController(text: b.bio);
    _gender = b.gender;

    for (final c in [_name, _email, _nis, _kelas, _sekolah, _phone, _birth, _address, _bio]) {
      c.addListener(_markDirty);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _nis.dispose();
    _kelas.dispose();
    _sekolah.dispose();
    _phone.dispose();
    _birth.dispose();
    _address.dispose();
    _bio.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (_dirty) return;
    setState(() => _dirty = true);
  }

  Future<void> _save() async {
    final b = Biodata.fromJson({});
    b.name = _name.text.trim();
    b.email = _email.text.trim();
    b.nisNim = _nis.text.trim();
    b.kelas = _kelas.text.trim();
    b.sekolah = _sekolah.text.trim();
    b.phone = _phone.text.trim();
    b.birthDate = _birth.text.trim();
    b.address = _address.text.trim();
    b.bio = _bio.text.trim();
    await context.read<AppState>().saveBiodata(b);

    if (!mounted) return;
    setState(() => _dirty = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Biodata tersimpan ✅')));
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _ProfileHeader(name: st.biodata.name.isEmpty ? 'Pengguna' : st.biodata.name, role: st.role),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Akun', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _InfoTile(
                        icon: Icons.mail_rounded,
                        title: 'Email',
                        value: st.biodata.email.isEmpty ? '-' : st.biodata.email,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _InfoTile(
                        icon: Icons.badge_rounded,
                        title: 'Role',
                        value: st.role == Role.guru ? 'Guru' : 'Siswa',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
                    color: scheme.surfaceContainerHighest.withOpacity(0.35),
                  ),
                  child: Row(
                    children: [
                      Icon(st.isLoggedIn ? Icons.verified_user_rounded : Icons.lock_outline_rounded, color: scheme.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          st.isLoggedIn ? 'Status: Login' : 'Status: Belum login (silakan login / register)',
                          style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (!st.isLoggedIn) ...[
                        TextButton(
                          onPressed: () => Navigator.of(context).pushNamed(Routes.register),
                          child: const Text('Register'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.of(context).pushNamed(Routes.login),
                          child: const Text('Login'),
                        ),
                      ] else ...[
                        FilledButton.tonalIcon(
                          onPressed: () async {
                            await context.read<AppState>().logout();
                            if (!context.mounted) return;
                            Navigator.of(context).pushNamedAndRemoveUntil(Routes.login, (r) => false);
                          },
                          icon: const Icon(Icons.logout_rounded),
                          label: const Text('Logout'),
                        ),
                      ],
                    ],
                  ),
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
                const Text('Informasi Akun', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                const SizedBox(height: 10),
                _FieldGrid(children: [
                  TextField(controller: _name, decoration: const InputDecoration(labelText: 'Nama')),
                  TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
                  TextField(controller: _nis, decoration: const InputDecoration(labelText: 'NIS / NIM')),
                  TextField(controller: _kelas, decoration: const InputDecoration(labelText: 'Kelas')),
                  TextField(controller: _sekolah, decoration: const InputDecoration(labelText: 'Sekolah / Kampus')),
                  TextField(controller: _phone, decoration: const InputDecoration(labelText: 'No. HP')),
                  DropdownButtonFormField<String>(
                    value: (_gender.isEmpty) ? null : _gender,
                    decoration: const InputDecoration(labelText: 'Jenis Kelamin'),
                    items: const [
                      DropdownMenuItem(value: 'Laki-laki', child: Text('Laki-laki')),
                      DropdownMenuItem(value: 'Perempuan', child: Text('Perempuan')),
                      DropdownMenuItem(value: 'Lainnya', child: Text('Lainnya')),
                    ],
                    onChanged: (v) {
                      setState(() {
                        _gender = v ?? '';
                        _dirty = true;
                      });
                    },
                  ),
                  TextField(controller: _birth, decoration: const InputDecoration(labelText: 'Tanggal Lahir')),
                  TextField(controller: _address, decoration: const InputDecoration(labelText: 'Alamat')),
                ]),
                const SizedBox(height: 10),
                TextField(controller: _bio, maxLines: 3, decoration: const InputDecoration(labelText: 'Bio Singkat')),
                const SizedBox(height: 12),
                if (_dirty)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('Simpan Biodata'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final String name;
  final Role role;
  const _ProfileHeader({required this.name, required this.role});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(colors: [scheme.primary, scheme.tertiary]),
      ),
      child: Row(
        children: [
          CircleAvatar(radius: 22, backgroundColor: Colors.white.withOpacity(0.18), child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
                const SizedBox(height: 4),
                Text(role == Role.guru ? 'Guru' : 'Siswa', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Icon(Icons.settings_accessibility_rounded, color: Colors.white.withOpacity(0.9)),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  const _InfoTile({required this.icon, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          Icon(icon, color: scheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w700, fontSize: 12)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _FieldGrid extends StatelessWidget {
  final List<Widget> children;
  const _FieldGrid({required this.children});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 520;
      if (!wide) {
        return Column(
          children: children
              .map((w) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: w,
                  ))
              .toList(),
        );
      }
      // two columns
      final left = <Widget>[];
      final right = <Widget>[];
      for (int i = 0; i < children.length; i++) {
        (i.isEven ? left : right).add(Padding(padding: const EdgeInsets.only(bottom: 10), child: children[i]));
      }
      return Row(
        children: [
          Expanded(child: Column(children: left)),
          const SizedBox(width: 12),
          Expanded(child: Column(children: right)),
        ],
      );
    });
  }
}
