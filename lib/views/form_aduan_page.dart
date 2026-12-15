import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/aduan_controller.dart';
import '../controllers/auth_controller.dart';
import '../models/aduan_model.dart';

class FormAduanPage extends StatefulWidget {
  final AduanModel? existing;

  const FormAduanPage({super.key, this.existing});

  @override
  State<FormAduanPage> createState() => _FormAduanPageState();
}

class _FormAduanPageState extends State<FormAduanPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulCtrl;
  late final TextEditingController _deskripsiCtrl;
  late String _selectedKategori;
  late String _selectedStatus;

  final AduanController controller = Get.find<AduanController>();
  final AuthController authController = Get.find<AuthController>();

  static const List<String> _kategoriOptions = [
    'Fasilitas',
    'Akademik',
    'Keuangan',
    'Kemahasiswaan',
  ];

  static const List<String> _statusOptions = [
    'Menunggu',
    'Diproses',
    'Selesai',
  ];

  @override
  void initState() {
    super.initState();
    _judulCtrl = TextEditingController(text: widget.existing?.judul ?? '');
    _deskripsiCtrl =
        TextEditingController(text: widget.existing?.deskripsi ?? '');
    _selectedKategori = widget.existing?.kategori ?? _kategoriOptions.first;
    _selectedStatus = widget.existing?.status ?? 'Menunggu';
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _deskripsiCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final isEdit = widget.existing != null;
    final canChangeStatus = authController.isPengelola;
    bool ok;

    if (!isEdit) {
      ok = await controller.addAduan(
        judul: _judulCtrl.text,
        deskripsi: _deskripsiCtrl.text,
        kategori: _selectedKategori,
      );
    } else {
      final finalStatus = canChangeStatus
          ? _selectedStatus
          : (widget.existing?.status ?? 'Menunggu');

      ok = await controller.editAduan(
        widget.existing!.copyWith(
          judul: _judulCtrl.text.trim(),
          deskripsi: _deskripsiCtrl.text.trim(),
          kategori: _selectedKategori,
          status: finalStatus,
        ),
      );
    }

    if (ok) {
      Get.back();
      Future.delayed(const Duration(milliseconds: 120), () {
        final ctx = Get.context;
        if (ctx != null) {
          ScaffoldMessenger.of(ctx).hideCurrentSnackBar();
          ScaffoldMessenger.of(ctx).showSnackBar(
            SnackBar(
              content: Text(
                isEdit ? 'Aduan berhasil diperbarui' : 'Aduan berhasil',
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    final canEditStatus = isEdit && authController.isPengelola;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Aduan' : 'Buat Aduan Baru'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _judulCtrl,
                decoration: const InputDecoration(
                  labelText: 'Judul Aduan',
                  hintText: 'Contoh: Proyektor ruang kelas rusak',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Judul aduan wajib diisi';
                  }
                  if (v.trim().length < 5) {
                    return 'Judul minimal 5 karakter';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _kategoriOptions.contains(_selectedKategori)
                    ? _selectedKategori
                    : _kategoriOptions.first,
                decoration: const InputDecoration(
                  labelText: 'Kategori Aduan',
                  border: OutlineInputBorder(),
                ),
                items: _kategoriOptions
                    .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedKategori = val);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _deskripsiCtrl,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi Detail',
                  hintText: 'Jelaskan lokasi, kronologi, atau detail kendala...',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Deskripsi aduan wajib diisi';
                  }
                  if (v.trim().length < 10) {
                    return 'Deskripsi minimal 10 karakter agar jelas';
                  }
                  return null;
                },
              ),
              if (canEditStatus) ...[
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _statusOptions.contains(_selectedStatus)
                      ? _selectedStatus
                      : _statusOptions.first,
                  decoration: const InputDecoration(
                    labelText: 'Status Aduan (Pengelola)',
                    border: OutlineInputBorder(),
                  ),
                  items: _statusOptions
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedStatus = val);
                  },
                ),
              ],
              const SizedBox(height: 24),
              Obx(
                    () => FilledButton.icon(
                  onPressed: controller.isSubmitting.value ? null : _submit,
                  icon: controller.isSubmitting.value
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Icon(Icons.save_outlined),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(isEdit ? 'Simpan Perubahan' : 'Kirim Aduan'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}