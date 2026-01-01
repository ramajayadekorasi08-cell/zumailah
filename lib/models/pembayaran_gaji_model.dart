class PembayaranGajiModel {
  final int? id;
  final int idKaryawan;
  final String namaKaryawan;
  final String periode;
  final double gajiPokok;
  final double bonus;
  final double potongan;
  final double totalGaji;
  final DateTime tanggalBayar;
  final String statusPembayaran;
  final String metodePembayaran;
  final String noRekening;
  final String namaBank;
  final String? keterangan;
  final String? nomorReferensi;

  PembayaranGajiModel({
    this.id,
    required this.idKaryawan,
    required this.namaKaryawan,
    required this.periode,
    required this.gajiPokok,
    this.bonus = 0,
    this.potongan = 0,
    required this.totalGaji,
    required this.tanggalBayar,
    this.statusPembayaran = 'pending',
    this.metodePembayaran = 'transfer_bank',
    required this.noRekening,
    required this.namaBank,
    this.keterangan,
    this.nomorReferensi,
  });

  factory PembayaranGajiModel.fromJson(Map<String, dynamic> json) {
    return PembayaranGajiModel(
      id: _parseInt(json['id']),
      idKaryawan: _parseInt(json['idKaryawan'] ?? json['id_karyawan']) ?? 0,
      namaKaryawan: _parseString(json['namaKaryawan'] ?? json['nama_karyawan']),
      periode: _parseString(json['periode']),
      gajiPokok: _parseDouble(json['gajiPokok'] ?? json['gaji_pokok'] ?? 0),
      bonus: _parseDouble(json['bonus'] ?? 0),
      potongan: _parseDouble(json['potongan'] ?? 0),
      totalGaji: _parseDouble(json['totalGaji'] ?? json['total_gaji'] ?? 0),
      tanggalBayar: _parseDate(json['tanggalBayar'] ?? json['tanggal_bayar']),
      statusPembayaran: _parseString(json['statusPembayaran'] ?? json['status_pembayaran'] ?? 'pending'),
      metodePembayaran: _parseString(json['metodePembayaran'] ?? json['metode_pembayaran'] ?? 'transfer_bank'),
      noRekening: _parseString(json['noRekening'] ?? json['no_rekening']),
      namaBank: _parseString(json['namaBank'] ?? json['nama_bank']),
      keterangan: json['keterangan']?.toString(),
      nomorReferensi: json['nomorReferensi']?.toString() ?? json['nomor_referensi']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'idKaryawan': idKaryawan,
      'namaKaryawan': namaKaryawan,
      'periode': periode,
      'gajiPokok': gajiPokok,
      'bonus': bonus,
      'potongan': potongan,
      'totalGaji': totalGaji,
      'tanggalBayar': tanggalBayar.toIso8601String(),
      'statusPembayaran': statusPembayaran,
      'metodePembayaran': metodePembayaran,
      'noRekening': noRekening,
      'namaBank': namaBank,
      if (keterangan != null) 'keterangan': keterangan,
      if (nomorReferensi != null) 'nomorReferensi': nomorReferensi,
    };
  }

  // ✅ Helper functions dengan null safety
  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }

  String get totalGajiFormatted {
    return 'Rp ${totalGaji.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    )}';
  }

  String get statusColor {
    switch (statusPembayaran.toLowerCase()) {
      case 'berhasil':
        return 'green';
      case 'gagal':
        return 'red';
      case 'proses':
        return 'orange';
      default:
        return 'grey';
    }
  }
}