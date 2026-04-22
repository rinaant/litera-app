import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../providers/providers.dart';
import '../home/home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;
  final _loginKey = GlobalKey<FormState>();
  final _regKey = GlobalKey<FormState>();
  final _lEmail = TextEditingController();
  final _lPass = TextEditingController();
  final _rName = TextEditingController();
  final _rEmail = TextEditingController();
  final _rPass = TextEditingController();
  bool _lObscure = true, _rObscure = true;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _tab.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tab.dispose();
    _lEmail.dispose(); _lPass.dispose();
    _rName.dispose(); _rEmail.dispose(); _rPass.dispose();
    super.dispose();
  }

  void _goHome() {
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.c1,
      body: SafeArea(
        child: Column(
          children: [
            // ── Brand Header ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 36, 24, 28),
              child: Column(children: [
                Container(
                  width: 60, height: 60,
                  decoration: BoxDecoration(color: AppColors.c2, borderRadius: BorderRadius.circular(18)),
                  child: const Icon(Icons.layers_rounded, color: AppColors.c5, size: 30),
                ),
                const SizedBox(height: 14),
                const Text('Litera',
                    style: TextStyle(color: AppColors.c5, fontSize: 26, fontWeight: FontWeight.w800,
                        fontFamily: 'Plus Jakarta Sans', letterSpacing: -0.5)),
                const SizedBox(height: 4),
                const Text('Kelola tugas & proyek Anda',
                    style: TextStyle(color: AppColors.c4, fontSize: 13)),
              ]),
            ),

            // ── Form Card ────────────────────────────────────────────────
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: Column(children: [
                  const SizedBox(height: 20),
                  // Tab bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(color: AppColors.c5, borderRadius: BorderRadius.circular(12)),
                      child: TabBar(
                        controller: _tab,
                        indicator: BoxDecoration(color: AppColors.c1, borderRadius: BorderRadius.circular(10)),
                        indicatorSize: TabBarIndicatorSize.tab,
                        labelColor: AppColors.c5,
                        unselectedLabelColor: AppColors.c3,
                        labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                        dividerColor: Colors.transparent,
                        tabs: const [Tab(text: 'Masuk'), Tab(text: 'Daftar')],
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: TabBarView(
                      controller: _tab,
                      children: [_loginForm(), _registerForm()],
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loginForm() => Consumer<AuthProvider>(
    builder: (_, auth, __) => SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _loginKey,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('Selamat Datang Kembali',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.c1)),
          const SizedBox(height: 4),
          const Text('Masuk untuk melanjutkan', style: TextStyle(color: AppColors.c3, fontSize: 13)),
          const SizedBox(height: 24),
          if (auth.status == AuthStatus.error && auth.error != null)
            _errorBox(auth.error!, auth.clearError),
          // Email
          TextFormField(
            controller: _lEmail,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              hintText: 'nama@email.com',
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined, color: AppColors.c3, size: 20),
            ),
            validator: (v) => v == null || !v.contains('@') ? 'Email tidak valid' : null,
          ),
          const SizedBox(height: 12),
          // Password
          TextFormField(
            controller: _lPass,
            obscureText: _lObscure,
            decoration: InputDecoration(
              hintText: 'Kata sandi',
              labelText: 'Kata Sandi',
              prefixIcon: const Icon(Icons.lock_outline, color: AppColors.c3, size: 20),
              suffixIcon: IconButton(
                icon: Icon(_lObscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: AppColors.c4, size: 20),
                onPressed: () => setState(() => _lObscure = !_lObscure),
              ),
            ),
            validator: (v) => v == null || v.isEmpty ? 'Kata sandi wajib diisi' : null,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: auth.status == AuthStatus.loading ? null : () async {
              if (!_loginKey.currentState!.validate()) return;
              final ok = await auth.login(_lEmail.text.trim(), _lPass.text);
              if (ok && mounted) _goHome();
            },
            child: auth.status == AuthStatus.loading
                ? const SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.login_rounded, size: 18),
                    SizedBox(width: 8),
                    Text('Masuk'),
                  ]),
          ),
        ]),
      ),
    ),
  );

  Widget _registerForm() => Consumer<AuthProvider>(
    builder: (_, auth, __) => SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _regKey,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('Buat Akun Baru',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.c1)),
          const SizedBox(height: 4),
          const Text('Gratis, tanpa syarat', style: TextStyle(color: AppColors.c3, fontSize: 13)),
          const SizedBox(height: 24),
          if (auth.status == AuthStatus.error && auth.error != null)
            _errorBox(auth.error!, auth.clearError),
          TextFormField(
            controller: _rName,
            decoration: const InputDecoration(
              hintText: 'Nama lengkap',
              labelText: 'Nama Lengkap',
              prefixIcon: Icon(Icons.person_outline, color: AppColors.c3, size: 20),
            ),
            validator: (v) => v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _rEmail,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              hintText: 'nama@email.com',
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined, color: AppColors.c3, size: 20),
            ),
            validator: (v) => v == null || !v.contains('@') ? 'Email tidak valid' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _rPass,
            obscureText: _rObscure,
            decoration: InputDecoration(
              hintText: 'Min 6 karakter',
              labelText: 'Kata Sandi',
              prefixIcon: const Icon(Icons.lock_outline, color: AppColors.c3, size: 20),
              suffixIcon: IconButton(
                icon: Icon(_rObscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: AppColors.c4, size: 20),
                onPressed: () => setState(() => _rObscure = !_rObscure),
              ),
            ),
            validator: (v) => v == null || v.length < 6 ? 'Min 6 karakter' : null,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: auth.status == AuthStatus.loading ? null : () async {
              if (!_regKey.currentState!.validate()) return;
              final ok = await auth.register(_rName.text.trim(), _rEmail.text.trim(), _rPass.text);
              if (ok && mounted) _goHome();
            },
            child: auth.status == AuthStatus.loading
                ? const SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.person_add_outlined, size: 18),
                    SizedBox(width: 8),
                    Text('Buat Akun'),
                  ]),
          ),
        ]),
      ),
    ),
  );

  Widget _errorBox(String msg, VoidCallback onClose) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.error.withOpacity(0.08),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.error.withOpacity(0.3)),
    ),
    child: Row(children: [
      const Icon(Icons.error_outline, color: AppColors.error, size: 18),
      const SizedBox(width: 8),
      Expanded(child: Text(msg, style: const TextStyle(color: AppColors.error, fontSize: 13))),
      GestureDetector(onTap: onClose, child: const Icon(Icons.close, size: 16, color: AppColors.error)),
    ]),
  );
}
