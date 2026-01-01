import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _adminKey = 'admin_data';
  static const String _karyawanKey = 'karyawan_data';
  static const String _pembayaranKey = 'pembayaran_data';
  static const String _tokenKey = 'auth_token';
  static const String _isInitializedKey = 'is_initialized';

  // Initialize data pertama kali
  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final isInitialized = prefs.getBool(_isInitializedKey) ?? false;

    if (!isInitialized) {
      // Data admin default
      await prefs.setString(_adminKey, jsonEncode({
        'id': 1,
        'name': 'Admin',
        'email': 'admin@example.com',
        'password': 'password123',
      }));

      // Data karyawan default
      final List<Map<String, dynamic>> defaultKaryawan = [
        {
          'id': 1,
          'nama': 'Budi Santoso',
          'jabatan': 'Dekorator Senior',
          'no_telepon': '081234567890',
          'email': 'budi@example.com',
          'no_rekening': '1234567890',
          'nama_bank': 'BCA',
          'nama_pemilik_rekening': 'Budi Santoso',
          'gaji_pokok': 5000000,
          'is_active': true,
        },
        {
          'id': 2,
          'nama': 'Siti Aminah',
          'jabatan': 'Dekorator Junior',
          'no_telepon': '081234567891',
          'email': 'siti@example.com',
          'no_rekening': '0987654321',
          'nama_bank': 'Mandiri',
          'nama_pemilik_rekening': 'Siti Aminah',
          'gaji_pokok': 3500000,
          'is_active': true,
        },
        {
          'id': 3,
          'nama': 'Ahmad Fauzi',
          'jabatan': 'Koordinator Tim',
          'no_telepon': '081234567892',
          'email': 'ahmad@example.com',
          'no_rekening': '5555666677',
          'nama_bank': 'BRI',
          'nama_pemilik_rekening': 'Ahmad Fauzi',
          'gaji_pokok': 6000000,
          'is_active': true,
        },
        {
          'id': 4,
          'nama': 'Dewi Lestari',
          'jabatan': 'Asisten Dekorator',
          'no_telepon': '081234567893',
          'email': 'dewi@example.com',
          'no_rekening': '3333444455',
          'nama_bank': 'BNI',
          'nama_pemilik_rekening': 'Dewi Lestari',
          'gaji_pokok': 3000000,
          'is_active': true,
        },
      ];

      await prefs.setString(_karyawanKey, jsonEncode(defaultKaryawan));

      // Data pembayaran default (bulan ini)
      final now = DateTime.now();
      final periode = _getPeriode(now);
      final List<Map<String, dynamic>> defaultPembayaran = [
        {
          'id': 1,
          'id_karyawan': 1,
          'nama_karyawan': 'Budi Santoso',
          'periode': periode,
          'gaji_pokok': 5000000,
          'bonus': 500000,
          'potongan': 100000,
          'total_gaji': 5400000,
          'tanggal_bayar': DateTime(now.year, now.month, 25).toIso8601String(),
          'status_pembayaran': 'berhasil',
          'metode_pembayaran': 'transfer_bank',
          'no_rekening': '1234567890',
          'nama_bank': 'BCA',
          'keterangan': 'Gaji bulan $periode',
          'nomor_referensi': 'TRX${DateTime.now().millisecondsSinceEpoch}',
        },
        {
          'id': 2,
          'id_karyawan': 2,
          'nama_karyawan': 'Siti Aminah',
          'periode': periode,
          'gaji_pokok': 3500000,
          'bonus': 300000,
          'potongan': 50000,
          'total_gaji': 3750000,
          'tanggal_bayar': DateTime(now.year, now.month, 25).toIso8601String(),
          'status_pembayaran': 'berhasil',
          'metode_pembayaran': 'transfer_bank',
          'no_rekening': '0987654321',
          'nama_bank': 'Mandiri',
          'keterangan': 'Gaji bulan $periode',
          'nomor_referensi': 'TRX${DateTime.now().millisecondsSinceEpoch + 1}',
        },
      ];

      await prefs.setString(_pembayaranKey, jsonEncode(defaultPembayaran));
      await prefs.setBool(_isInitializedKey, true);
    }
  }

  static String _getPeriode(DateTime date) {
    final months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  // ========== ADMIN ==========
  static Future<Map<String, dynamic>?> getAdmin() async {
    final prefs = await SharedPreferences.getInstance();
    final adminData = prefs.getString(_adminKey);
    if (adminData != null) {
      return jsonDecode(adminData);
    }
    return null;
  }

  // ========== TOKEN ==========
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // ========== KARYAWAN ==========
  static Future<List<Map<String, dynamic>>> getAllKaryawan() async {
    final prefs = await SharedPreferences.getInstance();
    final karyawanData = prefs.getString(_karyawanKey);
    if (karyawanData != null) {
      final List<dynamic> decoded = jsonDecode(karyawanData);
      return decoded.cast<Map<String, dynamic>>();
    }
    return [];
  }

  static Future<Map<String, dynamic>?> getKaryawanById(int id) async {
    final karyawanList = await getAllKaryawan();
    try {
      return karyawanList.firstWhere((karyawan) => karyawan['id'] == id);
    } catch (e) {
      return null;
    }
  }

  static Future<bool> saveKaryawan(Map<String, dynamic> karyawan) async {
    try {
      final karyawanList = await getAllKaryawan();
      
      if (karyawan['id'] == null) {
        int maxId = 0;
        for (var k in karyawanList) {
          if (k['id'] > maxId) maxId = k['id'];
        }
        karyawan['id'] = maxId + 1;
      }

      karyawanList.add(karyawan);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_karyawanKey, jsonEncode(karyawanList));
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> updateKaryawan(int id, Map<String, dynamic> updatedKaryawan) async {
    try {
      final karyawanList = await getAllKaryawan();
      final index = karyawanList.indexWhere((karyawan) => karyawan['id'] == id);

      if (index != -1) {
        updatedKaryawan['id'] = id;
        karyawanList[index] = updatedKaryawan;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_karyawanKey, jsonEncode(karyawanList));
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> deleteKaryawan(int id) async {
    try {
      final karyawanList = await getAllKaryawan();
      karyawanList.removeWhere((karyawan) => karyawan['id'] == id);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_karyawanKey, jsonEncode(karyawanList));
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<List<Map<String, dynamic>>> searchKaryawan(String keyword) async {
    final karyawanList = await getAllKaryawan();
    final lowerKeyword = keyword.toLowerCase();

    return karyawanList.where((karyawan) {
      final nama = karyawan['nama'].toString().toLowerCase();
      final jabatan = karyawan['jabatan'].toString().toLowerCase();
      return nama.contains(lowerKeyword) || jabatan.contains(lowerKeyword);
    }).toList();
  }

  // ========== PEMBAYARAN GAJI ==========
  static Future<List<Map<String, dynamic>>> getAllPembayaran() async {
    final prefs = await SharedPreferences.getInstance();
    final pembayaranData = prefs.getString(_pembayaranKey);
    if (pembayaranData != null) {
      final List<dynamic> decoded = jsonDecode(pembayaranData);
      return decoded.cast<Map<String, dynamic>>();
    }
    return [];
  }

  static Future<Map<String, dynamic>?> getPembayaranById(int id) async {
    final pembayaranList = await getAllPembayaran();
    try {
      return pembayaranList.firstWhere((pembayaran) => pembayaran['id'] == id);
    } catch (e) {
      return null;
    }
  }

  static Future<List<Map<String, dynamic>>> getPembayaranByKaryawan(int idKaryawan) async {
    final pembayaranList = await getAllPembayaran();
    return pembayaranList.where((p) => p['id_karyawan'] == idKaryawan).toList();
  }

  static Future<bool> savePembayaran(Map<String, dynamic> pembayaran) async {
    try {
      final pembayaranList = await getAllPembayaran();
      
      if (pembayaran['id'] == null) {
        int maxId = 0;
        for (var p in pembayaranList) {
          if (p['id'] > maxId) maxId = p['id'];
        }
        pembayaran['id'] = maxId + 1;
      }

      pembayaranList.add(pembayaran);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_pembayaranKey, jsonEncode(pembayaranList));
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> updatePembayaran(int id, Map<String, dynamic> updatedPembayaran) async {
    try {
      final pembayaranList = await getAllPembayaran();
      final index = pembayaranList.indexWhere((pembayaran) => pembayaran['id'] == id);

      if (index != -1) {
        updatedPembayaran['id'] = id;
        pembayaranList[index] = updatedPembayaran;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_pembayaranKey, jsonEncode(pembayaranList));
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> deletePembayaran(int id) async {
    try {
      final pembayaranList = await getAllPembayaran();
      pembayaranList.removeWhere((pembayaran) => pembayaran['id'] == id);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_pembayaranKey, jsonEncode(pembayaranList));
      return true;
    } catch (e) {
      return false;
    }
  }

  // ========== RESET ALL DATA ==========
  static Future<void> resetAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await initialize();
  }
}