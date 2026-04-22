import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../widgets/widgets.dart';

class TaskFormSheet extends StatefulWidget {
  final TaskModel? task;
  const TaskFormSheet({super.key, this.task});
  @override
  State<TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends State<TaskFormSheet> {
  final _key = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController();
  String _priority = 'medium', _status = 'todo';
  String? _projectId;
  DateTime? _due;
  bool _loading = false;

  bool get isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    if (isEdit) {
      final t = widget.task!;
      _titleCtrl.text = t.title;
      _descCtrl.text = t.description;
      _priority = t.priority;
      _status = t.status;
      _projectId = t.projectId;
      _tagsCtrl.text = t.tags.join(', ');
      if (t.dueDate != null) try { _due = DateTime.parse(t.dueDate!); } catch (_) {}
    }
  }

  @override
  void dispose() { _titleCtrl.dispose(); _descCtrl.dispose(); _tagsCtrl.dispose(); super.dispose(); }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _loading = true);

    final data = {
      'title': _titleCtrl.text.trim(),
      'description': _descCtrl.text.trim(),
      'priority': _priority,
      'status': _status,
      'dueDate': _due?.toIso8601String().split('T')[0],
      'projectId': _projectId,
      'tags': _tagsCtrl.text.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).toList(),
    };

    final prov = context.read<TaskProvider>();
    final ok = isEdit ? await prov.update(widget.task!.id, data) : await prov.create(data);

    if (mounted) {
      setState(() => _loading = false);
      if (ok) {
        Navigator.pop(context);
        showSnack(context, isEdit ? 'Tugas diperbarui!' : 'Tugas dibuat!');
      } else {
        showSnack(context, prov.error ?? 'Gagal menyimpan', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final projects = context.watch<ProjectProvider>().projects;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Form(
        key: _key,
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          children: [
            // Header
            Row(children: [
              Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.c4, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 8),
              Expanded(child: Text(isEdit ? 'Edit Tugas' : 'Tambah Tugas',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.c1))),
              TextButton(
                onPressed: _loading ? null : _save,
                child: _loading
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.c1))
                    : const Text('Simpan', style: TextStyle(color: AppColors.c1, fontWeight: FontWeight.w700)),
              ),
            ]),
            const SizedBox(height: 16),

            // Title
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Judul Tugas *', hintText: 'Masukkan judul...'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 12),

            // Description
            TextFormField(
              controller: _descCtrl,
              decoration: const InputDecoration(labelText: 'Deskripsi', hintText: 'Deskripsi (opsional)'),
              maxLines: 2,
            ),
            const SizedBox(height: 16),

            // Priority
            _label('Prioritas'),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: ['low', 'medium', 'high', 'urgent'].map((p) {
              final c = K.priorityColor[p] ?? AppColors.c3;
              final sel = _priority == p;
              return ChoiceChip(
                label: Text(K.priorityLabel[p] ?? p,
                    style: TextStyle(color: sel ? Colors.white : c, fontWeight: FontWeight.w600, fontSize: 12)),
                selected: sel,
                onSelected: (_) => setState(() => _priority = p),
                selectedColor: c,
                backgroundColor: c.withOpacity(0.1),
                showCheckmark: false,
              );
            }).toList()),
            const SizedBox(height: 14),

            // Status
            _label('Status'),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: ['todo', 'in_progress', 'completed'].map((s) {
              final c = K.statusColor[s] ?? AppColors.c3;
              final sel = _status == s;
              return ChoiceChip(
                label: Text(K.statusLabel[s] ?? s,
                    style: TextStyle(color: sel ? Colors.white : c, fontWeight: FontWeight.w600, fontSize: 12)),
                selected: sel,
                onSelected: (_) => setState(() => _status = s),
                selectedColor: c,
                backgroundColor: c.withOpacity(0.1),
                showCheckmark: false,
              );
            }).toList()),
            const SizedBox(height: 14),

            // Due date
            _label('Tenggat Waktu'),
            const SizedBox(height: 8),
            InkWell(
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _due ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                  builder: (c, w) => Theme(
                    data: Theme.of(c).copyWith(colorScheme: const ColorScheme.light(primary: AppColors.c1)),
                    child: w!,
                  ),
                );
                if (d != null) setState(() => _due = d);
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.c4.withOpacity(0.4)),
                ),
                child: Row(children: [
                  const Icon(Icons.calendar_today_outlined, color: AppColors.c3, size: 18),
                  const SizedBox(width: 10),
                  Expanded(child: Text(
                    _due != null ? '${_due!.day}/${_due!.month}/${_due!.year}' : 'Pilih tanggal (opsional)',
                    style: TextStyle(color: _due != null ? AppColors.c1 : AppColors.c4, fontSize: 14),
                  )),
                  if (_due != null) GestureDetector(
                    onTap: () => setState(() => _due = null),
                    child: const Icon(Icons.clear, size: 16, color: AppColors.c3),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 14),

            // Project
            if (projects.isNotEmpty) ...[
              _label('Proyek (opsional)'),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _projectId,
                decoration: const InputDecoration(hintText: 'Pilih proyek'),
                borderRadius: BorderRadius.circular(12),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Tanpa Proyek')),
                  ...projects.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))),
                ],
                onChanged: (v) => setState(() => _projectId = v),
              ),
              const SizedBox(height: 14),
            ],

            // Tags
            TextFormField(
              controller: _tagsCtrl,
              decoration: const InputDecoration(labelText: 'Tags', hintText: 'flutter, mobile, ui (pisah koma)'),
            ),
            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: _loading ? null : _save,
              child: _loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text(isEdit ? 'Simpan Perubahan' : 'Buat Tugas'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Text(text,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.c2, letterSpacing: 0.4));
}
