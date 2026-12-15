import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/aduan_controller.dart';
import '../controllers/auth_controller.dart';
import 'form_aduan_page.dart';

class  DetailAduanPage extends StatelessWidget {
  final String aduanId;

  DetailAduanPage({super.key, required this.aduanId});

  final AduanController controller = Get.find<AduanController>();
  final AuthController authController = Get.find<AuthController>();

  static const List<String> _statusOptions = [
    'Menunggu',
    'Diproses',
    'Selesai',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Aduan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Aduan',
            onPressed: () {
              final item =
              controller.aduanList.firstWhereOrNull((e) => e.id == aduanId);
              if (item != null) {
                Get.to(() => FormAduanPage(existing: item));
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Hapus Aduan',
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: Obx(() {
        final aduan =
        controller.aduanList.firstWhereOrNull((e) => e.id == aduanId);
        final isAdmin = authController.isPengelola;
        final submitting = controller.isSubmitting.value;

        if (aduan == null) {
          return const Center(child: Text('Data aduan tidak ditemukan.'));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Chip(label: Text(aduan.kategori)),
                  const SizedBox(width: 8),
                  Chip(
                    avatar: const Icon(Icons.info_outline, size: 16),
                    label: Text(aduan.status),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                aduan.judul,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'ID Aduan: #${aduan.id} • ${_formatDate(aduan.timestamp)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const Divider(height: 28),
              Text(
                'Deskripsi Lengkap',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                aduan.deskripsi,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const Divider(height: 28),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.person_pin_outlined),
                  title: Text('Pelapor: ${aduan.pelapor}'),
                  subtitle:
                  Text('Role login saat ini: ${authController.role.value}'),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                isAdmin
                    ? 'Ubah Status Tindak Lanjut (Pengelola)'
                    : 'Status Tindak Lanjut (Hanya Pengelola)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              if (!isAdmin)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    'Mahasiswa tidak dapat mengubah status menjadi Menunggu, Diproses, atau Selesai. Pengubahan status hanya dapat dilakukan oleh Pengelola.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              Wrap(
                spacing: 8,
                children: _statusOptions.map((status) {
                  final isCurrent = aduan.status == status;
                  return ChoiceChip(
                    label: Text(status),
                    selected: isCurrent,
                    onSelected: (!isAdmin || submitting || isCurrent)
                        ? null
                        : (_) => controller.editAduan(
                      aduan.copyWith(status: status),
                    ),
                  );
                }).toList(),
              ),
              if (submitting) ...[
                const SizedBox(height: 16),
                const LinearProgressIndicator(),
              ],
            ],
          ),
        );
      }),
    );
  }

  void _confirmDelete(BuildContext context) {
    Get.defaultDialog(
      title: 'Hapus Aduan',
      middleText: 'Yakin ingin menghapus aduan ini dari server?',
      textCancel: 'Batal',
      textConfirm: 'Hapus',
      onConfirm: () async {
        Get.back();
        final ok = await controller.removeAduan(aduanId);
        if (ok) Get.back();
      },
    );
  }

  String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/'
        '${local.year} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }
}