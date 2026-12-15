import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/aduan_controller.dart';
import '../controllers/auth_controller.dart';
import '../models/aduan_model.dart';
import 'detail_aduan_page.dart';
import 'form_aduan_page.dart';
import 'ringkasan_page.dart';

class AduanPage extends StatelessWidget {
  AduanPage({super.key});

  final AduanController controller = Get.put(AduanController());
  final AuthController authController = Get.find<AuthController>();

  static const List<String> _kategoriFilter = [
    'Semua',
    'Fasilitas',
    'Akademik',
    'Keuangan',
    'Kemahasiswaan',
  ];

  @override
  Widget build(BuildContext context) {
    final primaryBlue = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryBlue,
        surfaceTintColor: primaryBlue,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AspiraHub',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
            Obx(
                  () => Text(
                '${authController.username.value} • ${authController.role.value}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.92),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        actions: [
          Obx(
                () => IconButton(
              icon: Icon(
                controller.isNewestFirst.value
                    ? Icons.arrow_downward
                    : Icons.arrow_upward,
              ),
              tooltip: controller.isNewestFirst.value
                  ? 'Urutkan: Terbaru'
                  : 'Urutkan: Terlama',
              onPressed: controller.toggleSortOrder,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded),
            tooltip: 'Ringkasan & Profil',
            onPressed: () => Get.to(() => RingkasanPage()),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang',
            onPressed: controller.getAllAduan,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.to(() => const FormAduanPage()),
        icon: const Icon(Icons.add),
        label: const Text('Buat Aduan'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              onChanged: controller.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Cari judul, deskripsi, atau pelapor...',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          _buildFilterBar(),
          Expanded(
            child: Obx(() {
              final loading = controller.isLoading.value;
              final err = controller.errorMessage.value;
              final items = controller.filteredAduan;

              if (loading && controller.aduanList.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (err != null && controller.aduanList.isEmpty) {
                return _buildErrorState(err);
              }

              if (items.isEmpty) {
                return RefreshIndicator(
                  onRefresh: controller.getAllAduan,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 120),
                      Center(child: Text('Tidak ada data aduan yang sesuai.')),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.getAllAduan,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) =>
                      _buildAduanCard(context, items[index]),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return SizedBox(
      height: 48,
      child: Obx(
            () {
          final currentKat = controller.selectedKategori.value;
          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            scrollDirection: Axis.horizontal,
            itemCount: _kategoriFilter.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final kat = _kategoriFilter[index];
              return ChoiceChip(
                label: Text(kat),
                selected: currentKat == kat,
                onSelected: (_) => controller.setKategoriFilter(kat),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: controller.getAllAduan,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAduanCard(BuildContext context, AduanModel aduan) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Get.to(() => DetailAduanPage(aduanId: aduan.id)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Chip(
                    label: Text(aduan.kategori),
                    visualDensity: VisualDensity.compact,
                  ),
                  const SizedBox(width: 8),
                  _buildStatusBadge(aduan.status),
                  const Spacer(),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                aduan.judul,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                aduan.deskripsi,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Pelapor: ${aduan.pelapor}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatDate(aduan.timestamp),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    switch (status) {
      case 'Selesai':
        bgColor = Colors.green.shade100;
        break;
      case 'Diproses':
        bgColor = Colors.amber.shade100;
        break;
      default:
        bgColor = Colors.grey.shade200;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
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