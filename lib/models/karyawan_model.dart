class KaryawanModel {
  final int? id;
  final String nama;
  final String jabatan;
  final String noTelepon;
  final String email;
  final String noRekening;
  final String namaBank;
  final String namaPemilikRekening;
  final double gajiPokok;
  final bool isActive;

  KaryawanModel({
    this.id,
    required this.nama,
    required this.jabatan,
    required this.noTelepon,
    required this.email,
    required this.noRekening,
    required this.namaBank,
    required this.namaPemilikRekening,
    required this.gajiPokok,
    this.isActive = true,
  });

  factory KaryawanModel.fromJson(Map<String, dynamic> json) {
    return KaryawanModel(
      id: _parseInt(json['id']),
      nama: _parseString(json['nama'] ?? json['name']),
      jabatan: _parseString(json['jabatan']),
      noTelepon: _parseString(json['noTelepon'] ?? json['no_telepon'] ?? json['notelepon']),
      email: _parseString(json['email']),
      noRekening: _parseString(json['noRekening'] ?? json['no_rekening'] ?? json['norekening']),
      namaBank: _parseString(json['namaBank'] ?? json['nama_bank'] ?? json['namabank']),
      namaPemilikRekening: _parseString(json['namaPemilikRekening'] ?? json['nama_pemilik_rekening'] ?? json['namapemilikrekening']),
      gajiPokok: _parseDouble(json['gajiPokok'] ?? json['gaji_pokok'] ?? json['gajipokok'] ?? 0),
      isActive: _parseBool(json['isActive'] ?? json['is_active'] ?? json['isactive']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nama': nama,
      'jabatan': jabatan,
      'noTelepon': noTelepon,
      'email': email,
      'noRekening': noRekening,
      'namaBank': namaBank,
      'namaPemilikRekening': namaPemilikRekening,
      'gajiPokok': gajiPokok,
      'isActive': isActive,
    };
  }

  // ✅ Helper untuk parse int (handle null, String, int)
  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) {
      final parsed = int.tryParse(value);
      return parsed;
    }
    return null;
  }

  // ✅ Helper untuk parse String (handle null)
  static String _parseString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  // ✅ Helper untuk parse double (handle null, String, int, double)
  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value);
      return parsed ?? 0.0;
    }
    return 0.0;
  }

  // ✅ Helper untuk parse bool (handle null, String, bool)
  static bool _parseBool(dynamic value) {
    if (value == null) return true;
    if (value is bool) return value;
    if (value is String) {
      return value.toLowerCase() == 'true';
    }
    if (value is int) return value == 1;
    return true;
  }
}