import 'package:flutter/material.dart';

import '../../../controllers/apply_job_controller.dart';
import '../apply_job_avatar.dart';
import '../apply_job_colors.dart';
import '../../../../home/widgets/coffee_drip_card.dart';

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
        CoffeeDripCard(
          shape: CoffeeShape.tetesKanan,
          title: 'Riwayat Pendidikan',
          actionLabel: 'Tambah',
          actionIcon: Icons.add_circle_outline,
          onAction: controller.addPendidikanForm,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (controller.pendidikanForms.isEmpty)
                const Center(
                  child: Text('Belum ada data pendidikan.',
                      style: TextStyle(color: Colors.grey, fontSize: 13)),
                ),
        ...controller.pendidikanForms.asMap().entries.map((entry) {
          final index = entry.key;
          final form = entry.value;
          final isEditing = form['isEditing'] == true;
          final isSaved = form['id'] != null;

          return Container(
            margin: const EdgeInsets.only(bottom: 15),
            padding: const EdgeInsets.all(15),
            decoration: coffeeItemDecoration,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Riwayat #${index + 1}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    Row(
                      children: [
                        if (!isEditing)
                          IconButton(
                            icon: const Icon(
                              Icons.edit_note_rounded,
                              color: applyGold,
                            ),
                            onPressed: () =>
                                controller.setEducationEditing(
                              index,
                              true,
                            ),
                          ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                          ),
                          onPressed: () => isSaved
                              ? _confirmDelete(
                                  context,
                                  controller,
                                  type: 'pendidikan',
                                  id: form['id'].toString(),
                                  index: index,
                                )
                              : controller.removePendidikanForm(index),
                        ),
                      ],
                    ),
                  ],
                ),
                CoffeeInput(
                  icon: Icons.school_outlined,
                  label: 'Nama Institusi',
                  hint: 'Cth: Universitas X',
                  controller:
                      form['institusi'] as TextEditingController,
                  readOnly: !isEditing,
                ),
                CoffeeInput(
                  icon: Icons.menu_book_outlined,
                  label: 'Jurusan',
                  hint: 'Cth: Sistem Informasi',
                  controller: form['jurusan'] as TextEditingController,
                  readOnly: !isEditing,
                ),
                CoffeeInput(
                  icon: Icons.workspace_premium_outlined,
                  label: 'Tingkat',
                  hint: 'Cth: S1',
                  controller: form['tingkat'] as TextEditingController,
                  readOnly: !isEditing,
                ),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: isEditing
                            ? () => controller.selectDate(
                                  context,
                                  form['tahun_mulai']
                                      as TextEditingController,
                                )
                            : null,
                        child: AbsorbPointer(
                          child: CoffeeInput(
                            icon: Icons.calendar_month_rounded,
                            label: 'Tahun Mulai',
                            hint: 'YYYY-MM-DD',
                            controller: form['tahun_mulai']
                                as TextEditingController,
                            readOnly: !isEditing,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: isEditing
                            ? () => controller.selectDate(
                                  context,
                                  form['tahun_selesai']
                                      as TextEditingController,
                                )
                            : null,
                        child: AbsorbPointer(
                          child: CoffeeInput(
                            icon: Icons.calendar_month_rounded,
                            label: 'Tahun Selesai',
                            hint: 'YYYY-MM-DD',
                            controller: form['tahun_selesai']
                                as TextEditingController,
                            readOnly: !isEditing,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (isEditing)
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: () =>
                          controller.saveSinglePendidikan(index),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: applyBrown,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        'Simpan Perubahan',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        }),
            ],
          ),
        ),
        CoffeeDripCard(
          shape: CoffeeShape.gelombangBawah,
          title: 'Keahlian / Skill',
          actionLabel: 'Tambah',
          actionIcon: Icons.add_circle_outline,
          onAction: controller.addSkillForm,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (controller.skillForms.isEmpty)
                const Center(
                  child: Text('Belum ada data keahlian.',
                      style: TextStyle(color: Colors.grey, fontSize: 13)),
                ),
        ...controller.skillForms.asMap().entries.map((entry) {
          final index = entry.key;
          final form = entry.value;
          final isEditing = form['isEditing'] == true;
          final isSaved = form['id'] != null;

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: coffeeItemDecoration,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: CoffeeInput(
                        icon: Icons.star_outline_rounded,
                        label: 'Nama Skill',
                        hint: 'Cth: Keterampilan pelayanan',
                        controller:
                            form['nama_skill'] as TextEditingController,
                        readOnly: !isEditing,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
                      ),
                      onPressed: () => isSaved
                          ? _confirmDelete(
                              context,
                              controller,
                              type: 'skill',
                              id: form['id'].toString(),
                              index: index,
                            )
                          : controller.removeSkillForm(index),
                    ),
                  ],
                ),
                if (isEditing && !isSaved)
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: () =>
                          controller.saveSingleSkill(index),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: applyBrown,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        'Simpan',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        }),
            ],
          ),
        ),
        CoffeeDripCard(
          shape: CoffeeShape.tetesKiri,
          title: 'Pengalaman Kerja',
          actionLabel: 'Tambah',
          actionIcon: Icons.add_circle_outline,
          onAction: controller.addPengalamanForm,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (controller.pengalamanForms.isEmpty)
                const Center(
                  child: Text('Belum ada data pengalaman kerja.',
                      style: TextStyle(color: Colors.grey, fontSize: 13)),
                ),
        ...controller.pengalamanForms.asMap().entries.map((entry) {
          final index = entry.key;
          final form = entry.value;
          final isEditing = form['isEditing'] == true;
          final isSaved = form['id'] != null;

          return Container(
            margin: const EdgeInsets.only(bottom: 15),
            padding: const EdgeInsets.all(15),
            decoration: coffeeItemDecoration,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pengalaman #${index + 1}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    Row(
                      children: [
                        if (!isEditing)
                          IconButton(
                            icon: const Icon(
                              Icons.edit_note_rounded,
                              color: applyGold,
                            ),
                            onPressed: () =>
                                controller.setExperienceEditing(
                              index,
                              true,
                            ),
                          ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                          ),
                          onPressed: () => isSaved
                              ? _confirmDelete(
                                  context,
                                  controller,
                                  type: 'pengalaman',
                                  id: form['id'].toString(),
                                  index: index,
                                )
                              : controller.removePengalamanForm(index),
                        ),
                      ],
                    ),
                  ],
                ),
                CoffeeInput(
                  icon: Icons.store_outlined,
                  label: 'Nama Perusahaan',
                  hint: 'Cth: PT Makmur',
                  controller:
                      form['nama_perusahaan'] as TextEditingController,
                  readOnly: !isEditing,
                ),
                CoffeeInput(
                  icon: Icons.badge_outlined,
                  label: 'Posisi / Jabatan',
                  hint: 'Cth: Staff IT',
                  controller: form['posisi'] as TextEditingController,
                  readOnly: !isEditing,
                ),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: isEditing
                            ? () => controller.selectDate(
                                  context,
                                  form['tanggal_mulai']
                                      as TextEditingController,
                                )
                            : null,
                        child: AbsorbPointer(
                          child: CoffeeInput(
                            icon: Icons.calendar_month_rounded,
                            label: 'Tahun Mulai',
                            hint: 'YYYY-MM-DD',
                            controller: form['tanggal_mulai']
                                as TextEditingController,
                            readOnly: !isEditing,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: isEditing
                            ? () => controller.selectDate(
                                  context,
                                  form['tanggal_selesai']
                                      as TextEditingController,
                                )
                            : null,
                        child: AbsorbPointer(
                          child: CoffeeInput(
                            icon: Icons.calendar_month_rounded,
                            label: 'Tahun Selesai',
                            hint: 'YYYY-MM-DD',
                            controller: form['tanggal_selesai']
                                as TextEditingController,
                            readOnly: !isEditing,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                CoffeeInput(
                  icon: Icons.notes_rounded,
                  label: 'Deskripsi Pekerjaan',
                  hint: 'Jelaskan peran kerja Anda',
                  controller: form['deskripsi'] as TextEditingController,
                  isTextArea: true,
                  readOnly: !isEditing,
                ),
                if (isEditing)
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: () =>
                          controller.saveSinglePengalaman(index),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: applyBrown,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        'Simpan Perubahan',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        }),
            ],
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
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