import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/aduan_model.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class AduanApiService {
  static const String baseUrl = 'https://6b09caa56a4ecd58b007f08f.mockapi.io';
  static const String _endpoint = '$baseUrl/aduan';
  static const Duration _timeout = Duration(seconds: 12);

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Future<List<AduanModel>> fetchAduan() async {
    final response =
    await _send(() => http.get(Uri.parse(_endpoint), headers: _headers));
    final decoded = jsonDecode(response.body);

    final List<dynamic> rawList = decoded is List
        ? decoded
        : (decoded is Map<String, dynamic> && decoded['data'] is List
        ? decoded['data']
        : throw ApiException('Format respons data aduan tidak sesuai.'));

    return rawList
        .map((item) => AduanModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<AduanModel> createAduan(AduanModel aduan) async {
    final response = await _send(
          () => http.post(
        Uri.parse(_endpoint),
        headers: _headers,
        body: jsonEncode(aduan.toJson(includeId: false)),
      ),
    );
    final decoded = jsonDecode(response.body);
    final payload = (decoded is Map<String, dynamic> &&
        decoded['data'] is Map<String, dynamic>)
        ? decoded['data']
        : decoded;
    return AduanModel.fromJson(payload as Map<String, dynamic>);
  }

  Future<AduanModel> updateAduan(AduanModel aduan) async {
    final response = await _send(
          () => http.put(
        Uri.parse('$_endpoint/${aduan.id}'),
        headers: _headers,
        body: jsonEncode(aduan.toJson(includeId: true)),
      ),
    );
    final decoded = jsonDecode(response.body);
    final payload = (decoded is Map<String, dynamic> &&
        decoded['data'] is Map<String, dynamic>)
        ? decoded['data']
        : decoded;
    return AduanModel.fromJson(payload as Map<String, dynamic>);
  }

  Future<void> deleteAduan(String id) async {
    await _send(
            () => http.delete(Uri.parse('$_endpoint/$id'), headers: _headers));
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(_timeout);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response;
      }
      throw ApiException(
        _extractServerMessage(response.body) ??
            'Permintaan gagal (${response.statusCode}).',
        statusCode: response.statusCode,
      );
    } on SocketException {
      throw ApiException('Tidak ada koneksi internet. Periksa jaringan Anda.');
    } on TimeoutException {
      throw ApiException('Waktu koneksi habis. Server merespons terlalu lama.');
    } on FormatException {
      throw ApiException('Gagal memproses format data dari server.');
    }
  }

  String? _extractServerMessage(String body) {
    try {
      final map = jsonDecode(body);
      if (map is Map<String, dynamic> && map['message'] != null) {
        return map['message'].toString();
      }
    } catch (_) {}
    return null;
  }
}