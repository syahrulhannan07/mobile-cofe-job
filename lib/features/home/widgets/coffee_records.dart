// lib/features/profile/widgets/coffee_records.dart
import 'package:flutter/material.dart';
import 'coffee_drip_card.dart';

const _coffee = Color(0xFF635147);
const _coffeeDark = Color(0xFF4B362B);
const _cream = Color(0xFFF8F0E7);

enum CoffeeKind { pendidikan, skill, pengalaman }

typedef _Field = ({String key, String label, IconData icon, int type});
// type: 0 teks, 1 tahun, 2 tanggal, 3 paragraf

extension on CoffeeKind {
  String get title => switch (this) {
        CoffeeKind.pendidikan => 'Riwayat Pendidikan',
        CoffeeKind.skill => 'Keahlian / Skill',
        CoffeeKind.pengalaman => 'Pengalaman Kerja',
      };
  IconData get icon => switch (this) {
        CoffeeKind.pendidikan => Icons.school_rounded,
        CoffeeKind.skill => Icons.star_rounded,
        CoffeeKind.pengalaman => Icons.work_rounded,
      };
  CoffeeShape get shape => switch (this) {
        CoffeeKind.pendidikan => CoffeeShape.tetesKanan,
        CoffeeKind.skill => CoffeeShape.gelombangBawah,
        CoffeeKind.pengalaman => CoffeeShape.tetesKiri,
      };
  List<_Field> get fields => switch (this) {
        CoffeeKind.pendidikan => [
            (key: 'institusi', label: 'Nama Institusi', icon: Icons.school_outlined, type: 0),
            (key: 'jurusan', label: 'Jurusan', icon: Icons.menu_book_outlined, type: 0),
            (key: 'tingkat', label: 'Tingkat', icon: Icons.workspace_premium_outlined, type: 0),
            (key: 'tahun_mulai', label: 'Tahun Mulai', icon: Icons.event_outlined, type: 1),
            (key: 'tahun_selesai', label: 'Tahun Selesai', icon: Icons.event_available_outlined, type: 1),
          ],
        CoffeeKind.skill => [
            (key: 'nama_skill', label: 'Nama Skill', icon: Icons.star_outline_rounded, type: 0),
          ],
        CoffeeKind.pengalaman => [
            (key: 'nama_perusahaan', label: 'Nama Perusahaan', icon: Icons.store_outlined, type: 0),
            (key: 'posisi', label: 'Posisi', icon: Icons.badge_outlined, type: 0),
            (key: 'tanggal_mulai', label: 'Tanggal Mulai', icon: Icons.event_outlined, type: 2),
            (key: 'tanggal_selesai', label: 'Tanggal Selesai', icon: Icons.event_available_outlined, type: 2),
            (key: 'deskripsi', label: 'Deskripsi', icon: Icons.notes_rounded, type: 3),
          ],
      };
}

String _value(Map form, String key) =>
    (form[key] as TextEditingController).text.trim();

void writeCoffeeValues(Map form, Map<String, String> values) {
  values.forEach((k, v) => (form[k] as TextEditingController).text = v);
}

/// Modal form. Mengembalikan isian, atau null jika ditutup.
Future<Map<String, String>?> showCoffeeFormSheet(
  BuildContext context,
  CoffeeKind kind, {
  Map? form,
}) {
  return showModalBottomSheet<Map<String, String>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _FormSheet(kind, {
      for (final f in kind.fields)
        f.key: form == null ? '' : _value(form, f.key),
    }),
  );
}

class _FormSheet extends StatefulWidget {
  const _FormSheet(this.kind, this.initial);
  final CoffeeKind kind;
  final Map<String, String> initial;

  @override
  State<_FormSheet> createState() => _FormSheetState();
}

class _FormSheetState extends State<_FormSheet> {
  late final _c = {
    for (final e in widget.initial.entries)
      e.key: TextEditingController(text: e.value),
  };
  String? _error;

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController c) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(c.text) ?? DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );
    if (picked != null) c.text = picked.toIso8601String().substring(0, 10);
  }

  void _submit() {
    final first = widget.kind.fields.first;
    if (_c[first.key]!.text.trim().isEmpty) {
      setState(() => _error = '${first.label} harus diisi.');
      return;
    }
    Navigator.pop(
        context, {for (final e in _c.entries) e.key: e.value.text.trim()});
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: SingleChildScrollView(
          child: CoffeeDripCard(
            shape: CoffeeShape.tetesTengah,
            title: widget.kind.title,
            actionLabel: 'Tutup',
            actionIcon: Icons.close_rounded,
            onAction: () => Navigator.pop(context),
            child: Column(children: [
              for (final f in widget.kind.fields)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextField(
                    controller: _c[f.key],
                    readOnly: f.type == 2,
                    onTap: f.type == 2 ? () => _pickDate(_c[f.key]!) : null,
                    keyboardType: f.type == 1 ? TextInputType.number : null,
                    minLines: f.type == 3 ? 3 : 1,
                    maxLines: f.type == 3 ? 5 : 1,
                    decoration: coffeeFieldDecoration(
                        label: f.label, icon: f.icon),
                  ),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(_error!,
                      style: const TextStyle(color: Colors.red, fontSize: 12)),
                ),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                      backgroundColor: _coffee, foregroundColor: Colors.white),
                  child: const Text('Simpan',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Section berisi daftar data tersimpan atau tombol tambah saat kosong.
class CoffeeRecordSection extends StatelessWidget {
  const CoffeeRecordSection({
    super.key,
    required this.kind,
    required this.forms,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });
  final CoffeeKind kind;
  final List<Map<String, dynamic>> forms;
  final VoidCallback onAdd;
  final ValueChanged<int> onEdit, onDelete;

  @override
  Widget build(BuildContext context) {
    return CoffeeDripCard(
      shape: kind.shape,
      title: kind.title,
      actionLabel: 'Tambah',
      actionIcon: Icons.add_circle_outline,
      onAction: forms.isEmpty ? null : onAdd,
      child: Column(children: [
        if (forms.isEmpty) ...[
          CircleAvatar(
              radius: 28,
              backgroundColor: _cream,
              child: Icon(kind.icon, color: _coffee, size: 28)),
          const SizedBox(height: 10),
          const Text('Belum ada data',
              style: TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: onAdd,
            style: FilledButton.styleFrom(
                backgroundColor: _coffee, foregroundColor: Colors.white),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Tambah'),
          ),
        ],
        for (var i = 0; i < forms.length; i++) _record(i),
      ]),
    );
  }

  Widget _record(int i) {
    final form = forms[i];
    String v(String k) => _value(form, k);
    String range(String a, String b) => [v(a), v(b)]
        .where((s) => s.isNotEmpty)
        .join(' – ');
    final (main, sub, period, note) = switch (kind) {
      CoffeeKind.pendidikan => (
          v('institusi'),
          [v('tingkat'), v('jurusan')].where((s) => s.isNotEmpty).join(' · '),
          range('tahun_mulai', 'tahun_selesai'),
          ''
        ),
      CoffeeKind.skill => (v('nama_skill'), '', '', ''),
      CoffeeKind.pengalaman => (
          v('posisi').isEmpty ? v('nama_perusahaan') : v('posisi'),
          v('posisi').isEmpty ? '' : v('nama_perusahaan'),
          range('tanggal_mulai', 'tanggal_selesai'),
          v('deskripsi')
        ),
    };
    final unsaved = form['id'] == null ||
        form['isEditing'] == true ||
        form['gagal'] == true;

    Widget action(IconData icon, String tip, Color color, VoidCallback onTap) =>
        IconButton(
          tooltip: tip,
          onPressed: onTap,
          visualDensity: VisualDensity.compact,
          style: IconButton.styleFrom(
              backgroundColor: color.withValues(alpha: 0.1)),
          icon: Icon(icon, size: 18, color: color),
        );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      decoration: coffeeItemDecoration,
      child: Stack(children: [
        // tepi kiri berupa cairan kopi
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: 62,
          child: CustomPaint(painter: _SidePour()),
        ),
        Positioned(
          left: 11,
          top: 16,
          child: Icon(kind.icon, color: Colors.white, size: 22),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 76),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(68, 12, 8, 12),
            child: Row(children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(main.isEmpty ? '(Belum diisi)' : main,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: _coffeeDark)),
                    if (sub.isNotEmpty)
                      Text(sub,
                          style: const TextStyle(
                              fontSize: 12.5, color: _coffee)),
                    if (period.isNotEmpty)
                      Text(period,
                          style: const TextStyle(
                              fontSize: 11.5, color: Colors.grey)),
                    if (note.isNotEmpty)
                      Text(note,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 12, color: _coffeeDark)),
                    if (unsaved)
                      const Text('Belum tersimpan',
                          style:
                              TextStyle(fontSize: 11, color: Colors.redAccent)),
                  ],
                ),
              ),
              action(Icons.edit_rounded, 'Edit', _coffee, () => onEdit(i)),
              action(Icons.delete_outline_rounded, 'Hapus', Colors.redAccent,
                  () => onDelete(i)),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _SidePour extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    canvas.drawPath(
      Path()
        ..lineTo(46, 0)
        ..cubicTo(62, h * .16, 34, h * .30, 44, h * .48)
        ..cubicTo(56, h * .68, 56, h * .82, 38, h * .84)
        ..cubicTo(26, h * .86, 36, h * .96, 26, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = _coffee,
    );
  }

  @override
  bool shouldRepaint(_SidePour old) => false;
}