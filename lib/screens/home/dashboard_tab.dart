import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../widgets/widgets.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat Pagi';
    if (h < 15) return 'Selamat Siang';
    if (h < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final tasks = context.watch<TaskProvider>();
    final projects = context.watch<ProjectProvider>();
    final firstName = auth.user?.firstName ?? 'Pengguna';

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        slivers: [
          // ── App Bar ─────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 130,
            pinned: true,
            backgroundColor: AppColors.c1,
            leading: Builder(builder: (ctx) => IconButton(
              icon: const Icon(Icons.menu_rounded, color: AppColors.c4),
              onPressed: () => Scaffold.of(ctx).openDrawer(),
            )),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_rounded, color: AppColors.c4),
                onPressed: () {
                  tasks.load();
                  projects.load();
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: AppColors.c1,
                padding: const EdgeInsets.fromLTRB(20, 56, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text('${_greeting()}, $firstName! 👋',
                        style: const TextStyle(color: AppColors.c5, fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    const Text('Ini ringkasan aktivitas Anda hari ini',
                        style: TextStyle(color: AppColors.c4, fontSize: 12)),
                  ],
                ),
              ),
            ),
          ),

          // ── Content ──────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(delegate: SliverChildListDelegate([
              // Stat grid
              if (tasks.state == ViewState.loading)
                const SizedBox(height: 100, child: LoadingView()),

              if (tasks.state == ViewState.success) ...[
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.8,
                  children: [
                    StatCard(label: 'Total Tugas', value: tasks.stats.total.toString(),
                        icon: Icons.task_alt_rounded, color: AppColors.c1),
                    StatCard(label: 'Belum Mulai', value: tasks.stats.todo.toString(),
                        icon: Icons.radio_button_unchecked, color: const Color(0xFF6B7280)),
                    StatCard(label: 'Dikerjakan', value: tasks.stats.inProgress.toString(),
                        icon: Icons.pending_actions_rounded, color: AppColors.info),
                    StatCard(label: 'Selesai', value: tasks.stats.completed.toString(),
                        icon: Icons.check_circle_rounded, color: AppColors.success),
                  ],
                ),
                const SizedBox(height: 24),

                // Urgent tasks
                const SectionTitle('Tugas Mendesak', icon: Icons.local_fire_department_rounded),
                ...tasks.tasks
                    .where((t) => t.priority == 'urgent' && t.status != 'completed')
                    .take(4)
                    .map((t) => _MiniTaskCard(t)),
                if (tasks.tasks.where((t) => t.priority == 'urgent' && t.status != 'completed').isEmpty)
                  _emptyNote('Tidak ada tugas mendesak 🎉'),
                const SizedBox(height: 20),

                // Recent tasks
                const SectionTitle('Tugas Terbaru', icon: Icons.access_time_rounded),
                ...tasks.tasks.take(4).map((t) => _MiniTaskCard(t)),
                if (tasks.tasks.isEmpty) _emptyNote('Belum ada tugas. Tambahkan tugas pertama Anda!'),
                const SizedBox(height: 20),
              ],

              // Active projects
              if (projects.state == ViewState.success) ...[
                const SectionTitle('Proyek Aktif', icon: Icons.folder_rounded),
                ...projects.projects
                    .where((p) => p.status == 'in_progress')
                    .take(3)
                    .map((p) => _MiniProjectCard(p)),
                if (projects.projects.where((p) => p.status == 'in_progress').isEmpty)
                  _emptyNote('Tidak ada proyek aktif'),
              ],

              const SizedBox(height: 80),
            ])),
          ),
        ],
      ),
    );
  }

  Widget _emptyNote(String msg) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppColors.c5, borderRadius: BorderRadius.circular(12)),
    child: Text(msg, style: const TextStyle(color: AppColors.c3, fontSize: 13), textAlign: TextAlign.center),
  );
}

class _MiniTaskCard extends StatelessWidget {
  final TaskModel task;
  const _MiniTaskCard(this.task);

  @override
  Widget build(BuildContext context) {
    final pc = K.priorityColor[task.priority] ?? AppColors.c3;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: pc.withOpacity(0.25)),
      ),
      child: Row(children: [
        Container(width: 3, height: 36, margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(color: pc, borderRadius: BorderRadius.circular(2))),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(task.title,
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.c1,
                  decoration: task.status == 'completed' ? TextDecoration.lineThrough : null),
              maxLines: 1, overflow: TextOverflow.ellipsis),
          if (task.dueDate != null)
            Text('Tenggat: ${task.dueDate}',
                style: TextStyle(fontSize: 11, color: task.isOverdue ? AppColors.error : AppColors.c3)),
        ])),
        AppBadge(K.priorityLabel[task.priority] ?? '', pc),
      ]),
    );
  }
}

class _MiniProjectCard extends StatelessWidget {
  final ProjectModel p;
  const _MiniProjectCard(this.p);

  @override
  Widget build(BuildContext context) {
    final c = hexColor(p.color);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.c4.withOpacity(0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.c1)),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('${p.completedCount}/${p.taskCount} tugas', style: const TextStyle(fontSize: 11, color: AppColors.c3)),
          Text('${p.progress}%', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.c2)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: p.progress / 100,
            backgroundColor: AppColors.c5,
            valueColor: AlwaysStoppedAnimation(c),
            minHeight: 6,
          ),
        ),
      ]),
    );
  }
}
