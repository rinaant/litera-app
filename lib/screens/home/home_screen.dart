import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../providers/providers.dart';
import '../../widgets/widgets.dart';
import '../auth/auth_screen.dart';
import '../tasks/tasks_screen.dart';
import '../projects/projects_screen.dart';
import '../profile/profile_screen.dart';
import 'dashboard_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _idx = 0;
  final _pages = const [DashboardTab(), TasksScreen(), ProjectsScreen(), ProfileScreen()];
  final _titles = ['Beranda', 'Tugas Saya', 'Proyek', 'Profil Saya'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().load();
      context.read<ProjectProvider>().load();
      context.read<AuthProvider>().refreshProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      drawer: _buildDrawer(auth),
      body: IndexedStack(index: _idx, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _idx,
        onDestinationSelected: (i) => setState(() => _idx = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.check_circle_outline),
            selectedIcon: Icon(Icons.check_circle_rounded),
            label: 'Tugas',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            selectedIcon: Icon(Icons.folder_rounded),
            label: 'Proyek',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(AuthProvider auth) {
    final user = auth.user;
    final tasks = context.watch<TaskProvider>();
    return Drawer(
      backgroundColor: AppColors.c1,
      child: Column(children: [
        // Header brand
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Row(children: [
              Container(
                width: 38, height: 38,
                decoration: BoxDecoration(color: AppColors.c2, borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.layers_rounded, color: AppColors.c5, size: 18),
              ),
              const SizedBox(width: 10),
              const Text('Litera',
                  style: TextStyle(color: AppColors.c5, fontSize: 18, fontWeight: FontWeight.w800,
                      fontFamily: 'Plus Jakarta Sans')),
            ]),
          ),
        ),
        Divider(color: AppColors.c4.withOpacity(0.15), height: 1),

        // Nav items
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(children: [
              const SizedBox(height: 8),
              _navLabel('Menu Utama'),
              _navItem(Icons.pie_chart_rounded, 'Beranda', 0),
              _navItem(Icons.check_circle_outline, 'Tugas Saya', 1,
                  badge: tasks.stats.total > 0 ? tasks.stats.total.toString() : null),
              _navItem(Icons.folder_outlined, 'Proyek', 2),
              const SizedBox(height: 8),
              _navLabel('Akun'),
              _navItem(Icons.person_outline, 'Profil Saya', 3),
              const Spacer(),
              // Logout
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () async {
                  Navigator.pop(context);
                  await auth.logout();
                  if (mounted) {
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: const Row(children: [
                    Icon(Icons.logout_rounded, color: Color(0xFFB83232), size: 18),
                    SizedBox(width: 10),
                    Text('Keluar', style: TextStyle(color: Color(0xFFB83232), fontWeight: FontWeight.w600, fontSize: 14)),
                  ]),
                ),
              ),
            ]),
          ),
        ),

        // User card
        Divider(color: AppColors.c4.withOpacity(0.15), height: 1),
        InkWell(
          onTap: () {
            Navigator.pop(context);
            setState(() => _idx = 3);
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16) + EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
            child: Row(children: [
              UserAvatar(initials: user?.initials ?? '?', avatarUrl: user?.avatar, size: 36),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(user?.name ?? 'Pengguna',
                    style: const TextStyle(color: AppColors.c5, fontWeight: FontWeight.w700, fontSize: 13),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                const Text('Anggota', style: TextStyle(color: AppColors.c3, fontSize: 11)),
              ])),
              const Icon(Icons.chevron_right, color: AppColors.c4, size: 16),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _navLabel(String label) => Padding(
    padding: const EdgeInsets.only(left: 12, bottom: 4, top: 4),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Text(label.toUpperCase(),
          style: TextStyle(color: AppColors.c4.withOpacity(0.6), fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
    ),
  );

  Widget _navItem(IconData icon, String label, int idx, {String? badge}) {
    final selected = _idx == idx;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () {
        setState(() => _idx = idx);
        Navigator.pop(context);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.c3.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(children: [
          Icon(icon, color: selected ? AppColors.c5 : AppColors.c4.withOpacity(0.7), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label,
                style: TextStyle(
                  color: selected ? AppColors.c5 : AppColors.c4.withOpacity(0.7),
                  fontWeight: FontWeight.w600, fontSize: 14,
                )),
          ),
          if (badge != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: AppColors.c3, borderRadius: BorderRadius.circular(20)),
              child: Text(badge, style: const TextStyle(color: AppColors.c5, fontSize: 10, fontWeight: FontWeight.w700)),
            ),
        ]),
      ),
    );
  }
}
