import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../widgets/widgets.dart';

class ProjectFormSheet extends StatefulWidget {
  final ProjectModel? project;
  const ProjectFormSheet({super.key, this.project});
  @override
  State<ProjectFormSheet> createState() => _ProjectFormSheetState();
}

class _ProjectFormSheetState extends State<ProjectFormSheet> {
  final _key = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _status = 'planning';
  String _color = '#6B9071';
  DateTime? _deadline;
  bool _loading = false;

  bool get isEdit => widget.project != null;

  @override
  void initState() {
    super.initState();
    if (isEdit) {
      final p = widget.project!;
      _nameCtrl.text = p.name;
      _descCtrl.text = p.description;
      _status = p.status;
      _color = p.color;
      if (p.deadline != null) try { _deadline = DateTime.parse(p.deadline!.split('T')[0]); } catch (_) {}
    }
  }

  @override
  void dispose() { _nameCtrl.dispose(); _descCtrl.dispose(); super.dispose(); }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _loading = true);
    final data = {
      'name': _nameCtrl.text.trim(),
      'description': _descCtrl.text.trim(),
      'status': _status,
      'color': _color,
      'deadline': _deadline?.toIso8601String().split('T')[0],
    };
    final prov = context.read<ProjectProvider>();
    final ok = isEdit ? await prov.update(widget.project!.id, data) : await prov.create(data);
    if (mounted) {
      setState(() => _loading = false);
      if (ok) {
        Navigator.pop(context);
        showSnack(context, isEdit ? 'Proyek diperbarui!' : 'Proyek dibuat!');
      } else {
        showSnack(context, prov.error ?? 'Gagal menyimpan', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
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
            Expanded(child: Text(isEdit ? 'Edit Proyek' : 'Tambah Proyek',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.c1))),
            TextButton(
              onPressed: _loading ? null : _save,
              child: _loading
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.c1))
                  : const Text('Simpan', style: TextStyle(color: AppColors.c1, fontWeight: FontWeight.w700)),
            ),
          ]),
          const SizedBox(height: 16),

          // Name
          TextFormField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Nama Proyek *', hintText: 'Nama proyek...'),
            validator: (v) => v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
          ),
          const SizedBox(height: 12),

          // Description
          TextFormField(
            controller: _descCtrl,
            decoration: const InputDecoration(labelText: 'Deskripsi', hintText: 'Deskripsi (opsional)'),
            maxLines: 2,
          ),
          const SizedBox(height: 14),

          // Status
          _label('Status'),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: ['planning', 'in_progress', 'completed', 'on_hold'].map((s) {
            final c = K.projectStatusColor[s] ?? AppColors.c3;
            final sel = _status == s;
            return ChoiceChip(
              label: Text(K.projectStatusLabel[s] ?? s,
                  style: TextStyle(color: sel ? Colors.white : c, fontWeight: FontWeight.w600, fontSize: 12)),
              selected: sel,
              onSelected: (_) => setState(() => _status = s),
              selectedColor: c,
              backgroundColor: c.withOpacity(0.1),
              showCheckmark: false,
            );
          }).toList()),
          const SizedBox(height: 14),

          // Color picker
          _label('Warna Proyek'),
          const SizedBox(height: 8),
          Row(children: K.projectColors.map((c) {
            final hex = '#${c.value.toRadixString(16).substring(2).toUpperCase()}';
            final selected = _color.toLowerCase() == hex.toLowerCase();
            return GestureDetector(
              onTap: () => setState(() => _color = hex),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 32, height: 32,
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: c, shape: BoxShape.circle,
                  border: Border.all(color: selected ? AppColors.c1 : Colors.transparent, width: 3),
                ),
                child: selected ? const Icon(Icons.check, color: Colors.white, size: 16) : null,
              ),
            );
          }).toList()),
          const SizedBox(height: 14),

          // Deadline
          _label('Batas Waktu'),
          const SizedBox(height: 8),
          InkWell(
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _deadline ?? DateTime.now(),
                firstDate: DateTime(2020), lastDate: DateTime(2030),
                builder: (c, w) => Theme(data: Theme.of(c).copyWith(colorScheme: const ColorScheme.light(primary: AppColors.c1)), child: w!),
              );
              if (d != null) setState(() => _deadline = d);
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.bg, borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.c4.withOpacity(0.4)),
              ),
              child: Row(children: [
                const Icon(Icons.calendar_today_outlined, color: AppColors.c3, size: 18),
                const SizedBox(width: 10),
                Expanded(child: Text(
                  _deadline != null ? '${_deadline!.day}/${_deadline!.month}/${_deadline!.year}' : 'Batas waktu (opsional)',
                  style: TextStyle(color: _deadline != null ? AppColors.c1 : AppColors.c4, fontSize: 14),
                )),
                if (_deadline != null) GestureDetector(
                  onTap: () => setState(() => _deadline = null),
                  child: const Icon(Icons.clear, size: 16, color: AppColors.c3),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 24),

          ElevatedButton(
            onPressed: _loading ? null : _save,
            child: _loading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text(isEdit ? 'Simpan Perubahan' : 'Buat Proyek'),
          ),
        ],
      ),
    ),
  );

  Widget _label(String t) => Text(t,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.c2, letterSpacing: 0.4));
}
