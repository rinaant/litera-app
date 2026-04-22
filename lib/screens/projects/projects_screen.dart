import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../widgets/widgets.dart';
import 'project_form_sheet.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});
  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final _searchCtrl = TextEditingController();
  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Proyek'),
        leading: Builder(builder: (ctx) => IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => Scaffold.of(ctx).openDrawer(),
        )),
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: () => context.read<ProjectProvider>().load()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.c1, foregroundColor: AppColors.c5,
        onPressed: () => _showForm(context, null),
        icon: const Icon(Icons.add), label: const Text('Tambah'),
      ),
      body: Column(children: [
        // Search
        Container(
          color: AppColors.white,
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Cari proyek...',
              prefixIcon: const Icon(Icons.search, color: AppColors.c3, size: 20),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(icon: const Icon(Icons.clear, size: 18, color: AppColors.c3),
                      onPressed: () { _searchCtrl.clear(); context.read<ProjectProvider>().setSearch(''); })
                  : null,
            ),
            onChanged: (v) => context.read<ProjectProvider>().setSearch(v),
          ),
        ),

        Expanded(
          child: Consumer<ProjectProvider>(
            builder: (_, prov, __) {
              if (prov.state == ViewState.loading) return const LoadingView(message: 'Memuat proyek...');
              if (prov.state == ViewState.error) return ErrorView(message: prov.error ?? 'Error', retry: prov.load);
              if (prov.projects.isEmpty) {
                return const EmptyState(icon: Icons.folder_open_rounded,
                    message: 'Belum ada proyek.\nBuat proyek pertama Anda!');
              }
              return RefreshIndicator(
                color: AppColors.c3,
                onRefresh: prov.load,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                  itemCount: prov.projects.length,
                  itemBuilder: (_, i) => _ProjectCard(
                    project: prov.projects[i],
                    onEdit: () => _showForm(context, prov.projects[i]),
                    onDelete: () => _delete(context, prov, prov.projects[i]),
                  ),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }

  void _showForm(BuildContext ctx, ProjectModel? project) {
    showModalBottomSheet(
      context: ctx, isScrollControlled: true, useSafeArea: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => ProjectFormSheet(project: project),
    );
  }

  Future<void> _delete(BuildContext ctx, ProjectProvider prov, ProjectModel p) async {
    final ok = await showConfirmDialog(ctx,
        title: 'Hapus Proyek',
        message: 'Hapus "${p.name}"? Semua tugas dalam proyek ini akan dilepas.');
    if (ok && ctx.mounted) {
      final success = await prov.delete(p.id);
      if (ctx.mounted) showSnack(ctx, success ? 'Proyek dihapus' : 'Gagal menghapus', isError: !success);
    }
  }
}

class _ProjectCard extends StatelessWidget {
  final ProjectModel project;
  final VoidCallback onEdit, onDelete;
  const _ProjectCard({required this.project, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final c = hexColor(project.color);
    final sc = K.projectStatusColor[project.status] ?? AppColors.c3;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.c4.withOpacity(0.3)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: c.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
                child: Icon(Icons.folder_rounded, color: c, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(project.name,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.c1)),
                if (project.description.isNotEmpty)
                  Text(project.description, style: const TextStyle(fontSize: 12, color: AppColors.c3),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
              ])),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: AppColors.c3, size: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                onSelected: (v) { if (v == 'edit') onEdit(); else onDelete(); },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'edit', child: ListTile(dense: true, leading: Icon(Icons.edit_outlined, size: 18), title: Text('Edit'))),
                  const PopupMenuItem(value: 'delete', child: ListTile(dense: true, leading: Icon(Icons.delete_outline, size: 18, color: AppColors.error), title: Text('Hapus', style: TextStyle(color: AppColors.error)))),
                ],
              ),
            ]),
            const SizedBox(height: 14),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('${project.completedCount}/${project.taskCount} tugas selesai',
                  style: const TextStyle(fontSize: 12, color: AppColors.c3)),
              Text('${project.progress}%',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.c2)),
            ]),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: project.progress / 100,
                backgroundColor: AppColors.c5,
                valueColor: AlwaysStoppedAnimation(c),
                minHeight: 7,
              ),
            ),
            const SizedBox(height: 10),
            Row(children: [
              AppBadge(K.projectStatusLabel[project.status] ?? project.status, sc),
              if (project.deadline != null) ...[
                const SizedBox(width: 8),
                Text('📅 ${project.deadline!.split('T')[0]}',
                    style: const TextStyle(fontSize: 11, color: AppColors.c3)),
              ],
            ]),
          ]),
        ),
      ),
    );
  }
}
