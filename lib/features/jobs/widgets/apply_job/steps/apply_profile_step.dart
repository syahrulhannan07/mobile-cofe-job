import 'package:flutter/material.dart';

import '../../../controllers/apply_job_controller.dart';
import '../apply_job_avatar.dart';
import '../apply_job_colors.dart';
import '../../../../home/widgets/coffee_drip_card.dart';
import '../../../../home/widgets/coffee_records.dart';

class ApplyProfileStep extends StatelessWidget {
  final ApplyJobController controller;

  const ApplyProfileStep({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Center(
          child: Stack(
            children: [
              ApplyJobAvatar(
                radius: 50,
                name: controller.namaController.text,
                imageProvider: controller.profileImageProvider,
              ),
              if (controller.isEditingMaster)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: controller.pickImage,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: applyGold,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        CoffeeDripCard(
          shape: CoffeeShape.tetesTengah,
          title: 'Identitas Pribadi',
          actionLabel: 'Edit',
          actionIcon: Icons.edit_note_rounded,
          onAction: controller.isEditingMaster
              ? null
              : () => controller.setMasterEditing(true),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
        CoffeeInput(
          icon: Icons.person_outline,
          label: 'Nama Lengkap',
          hint: 'Masukkan nama lengkap',
          controller: controller.namaController,
          readOnly: !controller.isEditingMaster,
        ),
        GestureDetector(
          onTap: controller.isEditingMaster
              ? () => controller.selectDate(
                    context,
                    controller.ttlController,
                  )
              : null,
          child: AbsorbPointer(
            child: CoffeeInput(
              icon: Icons.calendar_month_rounded,
              label: 'Tanggal Lahir',
              hint: 'YYYY-MM-DD',
              controller: controller.ttlController,
              readOnly: !controller.isEditingMaster,
            ),
          ),
        ),
        InputDecorator(
                decoration: coffeeFieldDecoration(
                  label: 'Jenis Kelamin',
                  icon: Icons.wc_rounded,
                  enabled: controller.isEditingMaster,
                ),
                child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
                    isDense: true,
              value: controller.jenisKelamin,
              isExpanded: true,
              icon: Icon(
                Icons.arrow_drop_down,
                color: !controller.isEditingMaster
                    ? Colors.transparent
                    : Colors.grey,
              ),
              onChanged: controller.isEditingMaster
                  ? (value) {
                      if (value != null) controller.setGender(value);
                    }
                  : null,
              items: <String>['Laki-laki', 'Perempuan']
                  .map<DropdownMenuItem<String>>(
                    (value) => DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
        const SizedBox(height: 15),
        CoffeeInput(
          icon: Icons.phone_outlined,
          label: 'Nomor Telepon',
          hint: 'Masukkan nomor telepon aktif',
          controller: controller.noTelpController,
          keyboardType: TextInputType.phone,
          readOnly: !controller.isEditingMaster,
        ),
        CoffeeInput(
          icon: Icons.home_outlined,
          label: 'Alamat',
          hint: 'Jl. Contoh No 08',
          isTextArea: true,
          controller: controller.alamatController,
          readOnly: !controller.isEditingMaster,
        ),
        CoffeeInput(
          icon: Icons.notes_rounded,
          label: 'Tentang Saya',
          hint: 'Tulis deskripsi mengenai diri...',
          isTextArea: true,
          controller: controller.tentangSayaController,
          readOnly: !controller.isEditingMaster,
        ),
        if (controller.isEditingMaster)
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: controller.cancelMasterEditing,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: applyBrown),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Batal',
                    style: TextStyle(color: applyBrown),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: controller.updateMasterProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: applyBrown,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Simpan',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
            ],
          ),
        ),
        CoffeeRecordSection(
          kind: CoffeeKind.pendidikan,
          forms: controller.pendidikanForms,
          onAdd: () => _openForm(context, CoffeeKind.pendidikan),
          onEdit: (i) => _openForm(context, CoffeeKind.pendidikan, i),
          onDelete: (i) => _deleteRecord(context, CoffeeKind.pendidikan, i),
        ),
        CoffeeRecordSection(
          kind: CoffeeKind.skill,
          forms: controller.skillForms,
          onAdd: () => _openForm(context, CoffeeKind.skill),
          onEdit: (i) => _openForm(context, CoffeeKind.skill, i),
          onDelete: (i) => _deleteRecord(context, CoffeeKind.skill, i),
        ),
        CoffeeRecordSection(
          kind: CoffeeKind.pengalaman,
          forms: controller.pengalamanForms,
          onAdd: () => _openForm(context, CoffeeKind.pengalaman),
          onEdit: (i) => _openForm(context, CoffeeKind.pengalaman, i),
          onDelete: (i) => _deleteRecord(context, CoffeeKind.pengalaman, i),
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  List<Map<String, dynamic>> _forms(CoffeeKind kind) => switch (kind) {
        CoffeeKind.pendidikan => controller.pendidikanForms,
        CoffeeKind.skill => controller.skillForms,
        CoffeeKind.pengalaman => controller.pengalamanForms,
      };

  Future<void> _openForm(BuildContext context, CoffeeKind kind,
      [int? index]) async {
    final old = index == null ? null : _forms(kind)[index];
    final values = await showCoffeeFormSheet(context, kind, form: old);
    if (values == null) return;

    final oldId = old?['id']?.toString();
    // Skill tersimpan tidak bisa di-update: simpan yang baru, lalu hapus lama
    final gantiSkill = kind == CoffeeKind.skill && oldId != null;
    if (gantiSkill && values['nama_skill'] == old!['nama_skill'].text) return;

    var i = index ?? -1;
    if (index == null || gantiSkill) {
      switch (kind) {
        case CoffeeKind.pendidikan:
          controller.addPendidikanForm();
        case CoffeeKind.skill:
          controller.addSkillForm();
        case CoffeeKind.pengalaman:
          controller.addPengalamanForm();
      }
      i = _forms(kind).length - 1;
    } else if (oldId != null) {
      if (kind == CoffeeKind.pendidikan) {
        controller.setEducationEditing(i, true);
      } else {
        controller.setExperienceEditing(i, true);
      }
    }
    writeCoffeeValues(_forms(kind)[i], values);

    switch (kind) {
      case CoffeeKind.pendidikan:
        controller.saveSinglePendidikan(i);
      case CoffeeKind.pengalaman:
        controller.saveSinglePengalaman(i);
      case CoffeeKind.skill:
        await controller.saveSingleSkill(i);
        if (!gantiSkill) return;
        final list = controller.skillForms;
        final tersimpan = list.any((f) =>
            f['id'] != null &&
            f['id'].toString() != oldId &&
            f['nama_skill'].text == values['nama_skill']);
        final lama = list.indexWhere((f) => f['id']?.toString() == oldId);
        if (tersimpan && lama >= 0) {
          await controller.deleteProfileItem(
              type: 'skill', id: oldId, localIndex: lama);
        }
    }
  }

  void _deleteRecord(BuildContext context, CoffeeKind kind, int index) {
    final id = _forms(kind)[index]['id'];
    if (id != null) {
      _confirmDelete(context, controller,
          type: kind.name, id: id.toString(), index: index);
      return;
    }
    switch (kind) {
      case CoffeeKind.pendidikan:
        controller.removePendidikanForm(index);
      case CoffeeKind.skill:
        controller.removeSkillForm(index);
      case CoffeeKind.pengalaman:
        controller.removePengalamanForm(index);
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    ApplyJobController controller, {
    required String type,
    required String id,
    required int index,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: const Text('Hapus data ini secara permanen?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await controller.deleteProfileItem(
        type: type,
        id: id,
        localIndex: index,
      );
    }
  }
}