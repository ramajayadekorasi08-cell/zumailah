import 'dart:async';
import 'dart:convert';

class MockApiService {
  // Simulasi delay network
  static Future<void> _delay() async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  // Simulasi data karyawan di "server"
  static List<Map<String, dynamic>> _karyawanData = [
    {
      'id': 1,
      'nama': 'Budi Santoso',
      'jabatan': 'Dekorator Senior',
      'noTelepon': '081234567890',
      'email': 'budi@example.com',
      'noRekening': '1234567890',
      'namaBank': 'BCA',
      'namaPemilikRekening': 'Budi Santoso',
      'gajiPokok': 5000000,
      'isActive': true,
    },
    {
      'id': 2,
      'nama': 'Siti Aminah',
      'jabatan': 'Dekorator Junior',
      'noTelepon': '081234567891',
      'email': 'siti@example.com',
      'noRekening': '0987654321',
      'namaBank': 'Mandiri',
      'namaPemilikRekening': 'Siti Aminah',
      'gajiPokok': 3500000,
      'isActive': true,
    },
    {
      'id': 3,
      'nama': 'Ahmad Fauzi',
      'jabatan': 'Koordinator Tim',
      'noTelepon': '081234567892',
      'email': 'ahmad@example.com',
      'noRekening': '5555666677',
      'namaBank': 'BRI',
      'namaPemilikRekening': 'Ahmad Fauzi',
      'gajiPokok': 6000000,
      'isActive': true,
    },
  ];

  // Simulasi data pembayaran di "server"
  static List<Map<String, dynamic>> _pembayaranData = [];

  // GET - Ambil semua karyawan
  static Future<Map<String, dynamic>> getAllKaryawan() async {
    await _delay();
    return {
      'success': true,
      'data': _karyawanData,
    };
  }

  // GET - Ambil karyawan by ID
  static Future<Map<String, dynamic>> getKaryawanById(int id) async {
    await _delay();
    try {
      final karyawan = _karyawanData.firstWhere((k) => k['id'] == id);
      return {
        'success': true,
        'data': karyawan,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Karyawan tidak ditemukan',
      };
    }
  }

  // POST - Tambah karyawan
  static Future<Map<String, dynamic>> createKaryawan(Map<String, dynamic> data) async {
    await _delay();
    
    // Generate ID baru
    int maxId = _karyawanData.isEmpty ? 0 : _karyawanData.map((k) => k['id'] as int).reduce((a, b) => a > b ? a : b);
    data['id'] = maxId + 1;
    
    _karyawanData.add(data);
    
    return {
      'success': true,
      'message': 'Karyawan berhasil ditambahkan',
      'data': data,
    };
  }

  // PUT - Update karyawan
  static Future<Map<String, dynamic>> updateKaryawan(int id, Map<String, dynamic> data) async {
    await _delay();
    
    final index = _karyawanData.indexWhere((k) => k['id'] == id);
    if (index != -1) {
      data['id'] = id;
      _karyawanData[index] = data;
      return {
        'success': true,
        'message': 'Karyawan berhasil diupdate',
        'data': data,
      };
    }
    
    return {
      'success': false,
      'message': 'Karyawan tidak ditemukan',
    };
  }

  // DELETE - Hapus karyawan
  static Future<Map<String, dynamic>> deleteKaryawan(int id) async {
    await _delay();
    
    _karyawanData.removeWhere((k) => k['id'] == id);
    
    return {
      'success': true,
      'message': 'Karyawan berhasil dihapus',
    };
  }

  // GET - Ambil semua pembayaran
  static Future<Map<String, dynamic>> getAllPembayaran() async {
    await _delay();
    return {
      'success': true,
      'data': _pembayaranData,
    };
  }

  // GET - Ambil pembayaran by karyawan
  static Future<Map<String, dynamic>> getPembayaranByKaryawan(int idKaryawan) async {
    await _delay();
    final filtered = _pembayaranData.where((p) => p['idKaryawan'] == idKaryawan).toList();
    return {
      'success': true,
      'data': filtered,
    };
  }

  // POST - Proses pembayaran gaji
  static Future<Map<String, dynamic>> prosesPembayaran(Map<String, dynamic> data) async {
    await _delay();
    
    // Simulasi proses transfer
    await Future.delayed(const Duration(seconds: 2));
    
    // Generate ID dan nomor referensi
    int maxId = _pembayaranData.isEmpty ? 0 : _pembayaranData.map((p) => p['id'] as int).reduce((a, b) => a > b ? a : b);
    data['id'] = maxId + 1;
    data['nomorReferensi'] = 'TRX${DateTime.now().millisecondsSinceEpoch}';
    
    // Simulasi sukses 90%
    final random = DateTime.now().millisecondsSinceEpoch % 10;
    if (random < 9) {
      data['statusPembayaran'] = 'berhasil';
      _pembayaranData.add(data);
      return {
        'success': true,
        'message': 'Pembayaran berhasil diproses',
        'data': data,
      };
    } else {
      data['statusPembayaran'] = 'gagal';
      _pembayaranData.add(data);
      return {
        'success': false,
        'message': 'Pembayaran gagal, silakan coba lagi',
        'data': data,
      };
    }
  }

  // DELETE - Hapus pembayaran
  static Future<Map<String, dynamic>> deletePembayaran(int id) async {
    await _delay();
    
    _pembayaranData.removeWhere((p) => p['id'] == id);
    
    return {
      'success': true,
      'message': 'Pembayaran berhasil dihapus',
    };
  }
}