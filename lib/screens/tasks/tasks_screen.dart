import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../widgets/widgets.dart';
import 'task_form_sheet.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});
  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Tugas Saya'),
        leading: Builder(builder: (ctx) => IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => Scaffold.of(ctx).openDrawer(),
        )),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => context.read<TaskProvider>().load(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.c1,
        foregroundColor: AppColors.c5,
        onPressed: () => _showForm(context, null),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: Column(children: [
        // Search + Filter bar
        Container(
          color: AppColors.white,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(children: [
            // Search
            TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Cari tugas...',
                prefixIcon: const Icon(Icons.search, color: AppColors.c3, size: 20),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: AppColors.c3, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          context.read<TaskProvider>().setSearch('');
                        })
                    : null,
              ),
              onChanged: (v) => context.read<TaskProvider>().setSearch(v),
            ),
            const SizedBox(height: 10),
            // Filter chips
            _FilterChips(),
          ]),
        ),

        // Task list
        Expanded(
          child: Consumer<TaskProvider>(
            builder: (_, prov, __) {
              if (prov.state == ViewState.loading) {
                return const LoadingView(message: 'Memuat tugas...');
              }
              if (prov.state == ViewState.error) {
                return ErrorView(message: prov.error ?? 'Error', retry: prov.load);
              }
              if (prov.tasks.isEmpty) {
                return EmptyState(
                  icon: Icons.task_outlined,
                  message: prov.filterStatus.isNotEmpty || prov.filterPriority.isNotEmpty
                      ? 'Tidak ada tugas yang sesuai filter'
                      : 'Belum ada tugas.\nTambahkan tugas pertama Anda!',
                );
              }
              return RefreshIndicator(
                color: AppColors.c3,
                onRefresh: prov.load,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                  itemCount: prov.tasks.length,
                  itemBuilder: (_, i) => _TaskCard(
                    task: prov.tasks[i],
                    projects: context.read<ProjectProvider>().projects,
                    onEdit: () => _showForm(context, prov.tasks[i]),
                    onDelete: () => _delete(context, prov, prov.tasks[i]),
                    onStatusChange: (s) => prov.update(prov.tasks[i].id, {'status': s}),
                  ),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }

  void _showForm(BuildContext ctx, TaskModel? task) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => TaskFormSheet(task: task),
    );
  }

  Future<void> _delete(BuildContext ctx, TaskProvider prov, TaskModel task) async {
    final ok = await showConfirmDialog(ctx,
        title: 'Hapus Tugas',
        message: 'Hapus "${task.title}"? Tindakan ini tidak dapat dibatalkan.');
    if (ok && ctx.mounted) {
      final success = await prov.delete(task.id);
      if (ctx.mounted) showSnack(ctx, success ? 'Tugas dihapus' : prov.error ?? 'Gagal', isError: !success);
    }
  }
}

class _FilterChips extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final prov = context.watch<TaskProvider>();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        if (prov.filterStatus.isNotEmpty || prov.filterPriority.isNotEmpty)
          _chip(context, 'Reset', '', null,
              isActive: false,
              activeColor: AppColors.error,
              icon: Icons.clear,
              onTap: prov.clearFilters),
        const SizedBox(width: 6),
        for (final e in {'': 'Semua', 'todo': 'Belum', 'in_progress': 'Proses', 'completed': 'Selesai'}.entries) ...[
          _chip(context, e.value, e.key, null,
              isActive: prov.filterStatus == e.key && prov.filterPriority.isEmpty,
              onTap: () => prov.setFilter(status: e.key == prov.filterStatus ? '' : e.key, priority: '')),
          const SizedBox(width: 6),
        ],
        _chip(context, 'Darurat', 'urgent', K.priorityColor['urgent'],
            isActive: prov.filterPriority == 'urgent',
            onTap: () => prov.setFilter(priority: 'urgent' == prov.filterPriority ? '' : 'urgent')),
        const SizedBox(width: 6),
        _chip(context, 'Tinggi', 'high', K.priorityColor['high'],
            isActive: prov.filterPriority == 'high',
            onTap: () => prov.setFilter(priority: 'high' == prov.filterPriority ? '' : 'high')),
      ]),
    );
  }

  Widget _chip(BuildContext ctx, String label, String val, Color? color, {
    required bool isActive, VoidCallback? onTap, IconData? icon, Color? activeColor}) {
    final ac = activeColor ?? color ?? AppColors.c2;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? (ac) : Colors.transparent,
          border: Border.all(color: isActive ? ac : AppColors.c4.withOpacity(0.4)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 12, color: isActive ? Colors.white : ac), const SizedBox(width: 4)],
          Text(label,
              style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600,
                color: isActive ? Colors.white : (color ?? AppColors.c2),
              )),
        ]),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final TaskModel task;
  final List<ProjectModel> projects;
  final VoidCallback onEdit, onDelete;
  final Function(String) onStatusChange;

  const _TaskCard({required this.task, required this.projects, required this.onEdit, required this.onDelete, required this.onStatusChange});

  @override
  Widget build(BuildContext context) {
    final pc = K.priorityColor[task.priority] ?? AppColors.c3;
    final sc = K.statusColor[task.status] ?? AppColors.c3;
    final proj = projects.where((p) => p.id == (task.projectId ?? '')).firstOrNull;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.c4.withOpacity(0.3)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              // Priority bar
              Container(width: 3, height: 40, margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(color: pc, borderRadius: BorderRadius.circular(2))),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(task.title,
                    style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.c1,
                      decoration: task.status == 'completed' ? TextDecoration.lineThrough : null,
                      decorationColor: AppColors.c3,
                    ),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                if (task.description.isNotEmpty)
                  Text(task.description, style: const TextStyle(fontSize: 12, color: AppColors.c3),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
              ])),
              // Menu
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: AppColors.c3, size: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                onSelected: (v) {
                  if (v == 'edit') onEdit();
                  else if (v == 'delete') onDelete();
                  else onStatusChange(v);
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'edit', child: ListTile(dense: true, leading: Icon(Icons.edit_outlined, size: 18), title: Text('Edit'))),
                  if (task.status != 'completed') const PopupMenuItem(value: 'completed', child: ListTile(dense: true, leading: Icon(Icons.check_circle_outline, size: 18), title: Text('Tandai Selesai'))),
                  if (task.status != 'in_progress') const PopupMenuItem(value: 'in_progress', child: ListTile(dense: true, leading: Icon(Icons.pending_actions_outlined, size: 18), title: Text('Tandai Dikerjakan'))),
                  if (task.status != 'todo') const PopupMenuItem(value: 'todo', child: ListTile(dense: true, leading: Icon(Icons.undo, size: 18), title: Text('Belum Mulai'))),
                  const PopupMenuItem(value: 'delete', child: ListTile(dense: true, leading: Icon(Icons.delete_outline, size: 18, color: AppColors.error), title: Text('Hapus', style: TextStyle(color: AppColors.error)))),
                ],
              ),
            ]),
            const SizedBox(height: 10),
            Wrap(spacing: 6, runSpacing: 4, children: [
              AppBadge(K.priorityLabel[task.priority] ?? '', pc),
              AppBadge(K.statusLabel[task.status] ?? '', sc),
              if (task.dueDate != null)
                AppBadge('📅 ${task.dueDate}', task.isOverdue ? AppColors.error : AppColors.c3),
              if (proj != null) AppBadge('📁 ${proj.name}', AppColors.c3),
              ...task.tags.map((t) => AppBadge('#$t', AppColors.c4)),
            ]),
          ]),
        ),
      ),
    );
  }
}
