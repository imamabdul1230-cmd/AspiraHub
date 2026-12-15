import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/aduan_model.dart';
import '../services/aduan_api_service.dart';
import 'auth_controller.dart';

class AduanController extends GetxController {
  final AduanApiService _apiService;

  AduanController({AduanApiService? apiService})
      : _apiService = apiService ?? AduanApiService();

  final RxList<AduanModel> aduanList = <AduanModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxnString errorMessage = RxnString();

  final RxString selectedKategori = 'Semua'.obs;
  final RxString searchQuery = ''.obs;
  final RxBool isNewestFirst = true.obs;

  List<AduanModel> get filteredAduan {
    final query = searchQuery.value.trim().toLowerCase();

    final result = aduanList.where((item) {
      final matchKategori = selectedKategori.value == 'Semua' ||
          item.kategori == selectedKategori.value;
      final matchSearch = query.isEmpty ||
          item.judul.toLowerCase().contains(query) ||
          item.deskripsi.toLowerCase().contains(query) ||
          item.pelapor.toLowerCase().contains(query);
      return matchKategori && matchSearch;
    }).toList();

    result.sort((a, b) => isNewestFirst.value
        ? b.timestamp.compareTo(a.timestamp)
        : a.timestamp.compareTo(b.timestamp));

    return result;
  }

  int get totalAduan => aduanList.length;
  int get totalMenunggu =>
      aduanList.where((e) => e.status == 'Menunggu').length;
  int get totalDiproses =>
      aduanList.where((e) => e.status == 'Diproses').length;
  int get totalSelesai =>
      aduanList.where((e) => e.status == 'Selesai').length;

  @override
  void onInit() {
    super.onInit();
    getAllAduan();
  }

  Future<void> getAllAduan() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final data = await _apiService.fetchAduan();
      aduanList.assignAll(data);
    } catch (e) {
      errorMessage.value = _parseError(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addAduan({
    required String judul,
    required String deskripsi,
    required String kategori,
  }) async {
    isSubmitting.value = true;
    errorMessage.value = null;
    try {
      final auth = Get.find<AuthController>();
      final namaPelapor = auth.username.value.trim().isNotEmpty
          ? auth.username.value.trim()
          : 'Mahasiswa';

      final draft = AduanModel(
        id: '',
        judul: judul.trim(),
        deskripsi: deskripsi.trim(),
        kategori: kategori,
        status: 'Menunggu',
        pelapor: namaPelapor,
        nomorKaca: auth.role.value,
        timestamp: DateTime.now(),
      );

      final created = await _apiService.createAduan(draft);
      aduanList.insert(0, created);
      return true;
    } catch (e) {
      final msg = _parseError(e);
      errorMessage.value = msg;
      _showToast('Gagal Mengirim: $msg');
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> editAduan(AduanModel updatedAduan) async {
    isSubmitting.value = true;
    errorMessage.value = null;
    try {
      final auth = Get.find<AuthController>();
      final existingIndex =
      aduanList.indexWhere((item) => item.id == updatedAduan.id);
      final oldStatus =
      existingIndex != -1 ? aduanList[existingIndex].status : 'Menunggu';

      final payload = auth.isPengelola
          ? updatedAduan
          : updatedAduan.copyWith(status: oldStatus);

      final result = await _apiService.updateAduan(payload);
      if (existingIndex != -1) {
        aduanList[existingIndex] = result;
      }
      _showToast('Aduan berhasil diperbarui.');
      return true;
    } catch (e) {
      final msg = _parseError(e);
      errorMessage.value = msg;
      _showToast('Gagal Memperbarui: $msg');
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> removeAduan(String id) async {
    isSubmitting.value = true;
    errorMessage.value = null;
    try {
      await _apiService.deleteAduan(id);
      aduanList.removeWhere((item) => item.id == id);
      _showToast('Aduan berhasil dihapus.');
      return true;
    } catch (e) {
      final msg = _parseError(e);
      errorMessage.value = msg;
      _showToast('Gagal Menghapus: $msg');
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  void setKategoriFilter(String kategori) => selectedKategori.value = kategori;
  void setSearchQuery(String query) => searchQuery.value = query;
  void toggleSortOrder() => isNewestFirst.value = !isNewestFirst.value;

  String _parseError(Object error) {
    if (error is ApiException) return error.message;
    return 'Terjadi kesalahan tak terduga: $error';
  }

  void _showToast(String message) {
    final ctx = Get.context;
    if (ctx == null) return;
    ScaffoldMessenger.of(ctx).hideCurrentSnackBar();
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}