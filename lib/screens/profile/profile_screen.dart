import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../providers/providers.dart';
import '../../widgets/widgets.dart';
import '../auth/auth_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _editing = false;
  final _nameCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() { _nameCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final tasks = context.watch<TaskProvider>();
    final projects = context.watch<ProjectProvider>();
    final user = auth.user;

    // Sync name field when user loads
    if (user != null && !_editing) _nameCtrl.text = user.name;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Profil Saya'),
        leading: Builder(builder: (ctx) => IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => Scaffold.of(ctx).openDrawer(),
        )),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () async {
              await auth.refreshProfile();
              if (mounted) showSnack(context, 'Profil diperbarui');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          // ── Profile Card ─────────────────────────────────────────────
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.c4.withOpacity(0.3)),
            ),
            child: Column(children: [
              // Cover
              Container(
                height: 100,
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.c1, AppColors.c2, AppColors.c3],
                  ),
                ),
              ),
              // Avatar + info
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Transform.translate(
                      offset: const Offset(0, -36),
                    child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.white, width: 4),
                       ),
                       child: UserAvatar(
                          initials: user?.initials ?? '?',
                         avatarUrl: user?.avatar,
                         size: 72,
                       ),
                     ),
                    ),
                    TextButton.icon(
                      onPressed: () => setState(() {
                        _editing = !_editing;
                        if (!_editing && user != null) _nameCtrl.text = user.name;
                      }),
                      icon: Icon(_editing ? Icons.close : Icons.edit_outlined, size: 16),
                      label: Text(_editing ? 'Batal' : 'Edit'),
                      style: TextButton.styleFrom(foregroundColor: AppColors.c2),
                    ),
                  ]),
                  const SizedBox(height: 8),
                  if (!_editing) ...[
                    Text(user?.name ?? '-',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.c1)),
                    const SizedBox(height: 2),
                    Text(user?.email ?? '-', style: const TextStyle(color: AppColors.c3, fontSize: 14)),
                    if (user?.createdAt != null) ...[
                      const SizedBox(height: 4),
                      Text('Bergabung sejak ${_formatDate(user!.createdAt!)}',
                          style: const TextStyle(color: AppColors.c4, fontSize: 12)),
                    ],
                  ] else ...[
                    TextField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _saving ? null : () async {
                          if (_nameCtrl.text.trim().isEmpty) return;
                          setState(() => _saving = true);
                          final ok = await auth.updateProfile(_nameCtrl.text.trim());
                          setState(() { _saving = false; _editing = false; });
                          if (mounted) showSnack(context, ok ? 'Profil diperbarui!' : auth.error ?? 'Gagal', isError: !ok);
                        },
                        icon: _saving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.save_outlined, size: 18),
                        label: const Text('Simpan Perubahan'),
                      ),
                    ),
                  ],
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 16),

          // ── Stats ────────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.c4.withOpacity(0.3)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Statistik', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.c1)),
              const SizedBox(height: 14),
              Row(children: [
                _statItem('Total Tugas', tasks.stats.total.toString(), AppColors.c1),
                _divider(),
                _statItem('Diselesaikan', tasks.stats.completed.toString(), AppColors.success),
                _divider(),
                _statItem('Proyek', projects.projects.length.toString(), AppColors.c3),
              ]),
            ]),
          ),
          const SizedBox(height: 16),

          // ── Account Settings ─────────────────────────────────────────
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.c4.withOpacity(0.3)),
            ),
            child: Column(children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Align(alignment: Alignment.centerLeft,
                    child: Text('Akun', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.c1))),
              ),
              _settingTile(Icons.email_outlined, 'Email', user?.email ?? '-', null),
              _settingTile(Icons.shield_outlined, 'Kata Sandi', '••••••••', null),
              Divider(color: AppColors.c4.withOpacity(0.3), height: 1),
              _settingTile(Icons.logout_rounded, 'Keluar', '', () async {
                final ok = await showConfirmDialog(context,
                    title: 'Keluar', message: 'Apakah Anda yakin ingin keluar?');
                if (ok && mounted) {
                  await auth.logout();
                  if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
                }
              }, isDestructive: true),
            ]),
          ),
          const SizedBox(height: 80),
        ]),
      ),
    );
  }

  Widget _statItem(String label, String val, Color color) => Expanded(
    child: Column(children: [
      Text(val, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
      const SizedBox(height: 4),
      Text(label, style: const TextStyle(fontSize: 12, color: AppColors.c3)),
    ]),
  );

  Widget _divider() => Container(
    width: 1, height: 40,
    margin: const EdgeInsets.symmetric(horizontal: 8),
    color: AppColors.c4.withOpacity(0.3),
  );

  Widget _settingTile(IconData icon, String title, String subtitle, VoidCallback? onTap, {bool isDestructive = false}) {
    final color = isDestructive ? AppColors.error : AppColors.c1;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          Icon(icon, size: 20, color: isDestructive ? AppColors.error : AppColors.c3),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
            if (subtitle.isNotEmpty) Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.c3)),
          ])),
          if (onTap != null) Icon(Icons.chevron_right, color: AppColors.c4, size: 18),
        ]),
      ),
    );
  }

  String _formatDate(String isoDate) {
    try {
      final d = DateTime.parse(isoDate);
      const months = ['Jan','Feb','Mar','Apr','Mei','Jun','Jul','Agu','Sep','Okt','Nov','Des'];
      return '${d.day} ${months[d.month - 1]} ${d.year}';
    } catch (_) {
      return isoDate;
    }
  }
}
