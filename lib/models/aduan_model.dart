class AduanModel {
  final String id;
  final String judul;
  final String deskripsi;
  final String kategori;
  final String status;
  final String pelapor;
  final String nomorKaca;
  final DateTime timestamp;

  AduanModel({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.kategori,
    required this.status,
    this.pelapor = 'Mahasiswa',
    this.nomorKaca = '-',
    required this.timestamp,
  });

  factory AduanModel.fromJson(Map<String, dynamic> json) {
    return AduanModel(
      id: json['id']?.toString() ?? '',
      judul: json['judul']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString() ?? '',
      kategori: json['kategori']?.toString() ?? 'Umum',
      status: json['status']?.toString() ?? 'Menunggu',
      pelapor: json['pelapor']?.toString() ?? 'Mahasiswa',
      nomorKaca: json['nomorKaca']?.toString() ?? '-',
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson({bool includeId = false}) {
    final map = <String, dynamic>{
      'judul': judul,
      'deskripsi': deskripsi,
      'kategori': kategori,
      'status': status,
      'pelapor': pelapor,
      'nomorKaca': nomorKaca,
      'timestamp': timestamp.toIso8601String(),
    };
    if (includeId && id.isNotEmpty) {
      map['id'] = id;
    }
    return map;
  }

  AduanModel copyWith({
    String? id,
    String? judul,
    String? deskripsi,
    String? kategori,
    String? status,
    String? pelapor,
    String? nomorKaca,
    DateTime? timestamp,
  }) {
    return AduanModel(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      deskripsi: deskripsi ?? this.deskripsi,
      kategori: kategori ?? this.kategori,
      status: status ?? this.status,
      pelapor: pelapor ?? this.pelapor,
      nomorKaca: nomorKaca ?? this.nomorKaca,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}