import '../config/api_config.dart';
import '../models/karyawan_model.dart';
import 'auth_service.dart';
import 'api_service.dart'; // Import API Service

class KaryawanService {
  // Get All Karyawan
  static Future<Map<String, dynamic>> getAllKaryawan() async {
    try {
      final token = await AuthService.getToken();

      if (token == null) {
        return {
          'success': false,
          'message': 'Token tidak ditemukan, silakan login',
        };
      }

      // Call Real MockAPI
      final response = await ApiService.get(
        endpoint: ApiConfig.karyawan,
        token: token,
      );

      if (response['success']) {
        final List<dynamic> data = response['data'];
        final List<KaryawanModel> karyawanList = data
            .map((json) => KaryawanModel.fromJson(json))
            .toList();

        return {
          'success': true,
          'data': karyawanList,
          'message': 'Berhasil mengambil data karyawan',
        };
      }

      return response;
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan: ${e.toString()}',
      };
    }
  }

  // Get Karyawan by ID
  static Future<Map<String, dynamic>> getKaryawanById(int id) async {
    try {
      final token = await AuthService.getToken();

      if (token == null) {
        return {
          'success': false,
          'message': 'Token tidak ditemukan, silakan login',
        };
      }

      final response = await ApiService.get(
        endpoint: ApiConfig.karyawanById(id),
        token: token,
      );

      if (response['success']) {
        final karyawan = KaryawanModel.fromJson(response['data']);

        return {
          'success': true,
          'data': karyawan,
          'message': 'Berhasil mengambil detail karyawan',
        };
      }

      return response;
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan: ${e.toString()}',
      };
    }
  }

  // Create Karyawan
  static Future<Map<String, dynamic>> createKaryawan({
    required String nama,
    required String jabatan,
    required String noTelepon,
    required String email,
    required String noRekening,
    required String namaBank,
    required String namaPemilikRekening,
    required double gajiPokok,
  }) async {
    try {
      final token = await AuthService.getToken();

      if (token == null) {
        return {
          'success': false,
          'message': 'Token tidak ditemukan, silakan login',
        };
      }

      final data = {
        'nama': nama,
        'jabatan': jabatan,
        'noTelepon': noTelepon,
        'email': email,
        'noRekening': noRekening,
        'namaBank': namaBank,
        'namaPemilikRekening': namaPemilikRekening,
        'gajiPokok': gajiPokok,
        'isActive': true,
      };

      final response = await ApiService.post(
        endpoint: ApiConfig.karyawan,
        body: data,
        token: token,
      );

      return response;
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan: ${e.toString()}',
      };
    }
  }

  // Update Karyawan
  static Future<Map<String, dynamic>> updateKaryawan({
    required int id,
    required String nama,
    required String jabatan,
    required String noTelepon,
    required String email,
    required String noRekening,
    required String namaBank,
    required String namaPemilikRekening,
    required double gajiPokok,
    bool? isActive,
  }) async {
    try {
      final token = await AuthService.getToken();

      if (token == null) {
        return {
          'success': false,
          'message': 'Token tidak ditemukan, silakan login',
        };
      }

      final data = {
        'nama': nama,
        'jabatan': jabatan,
        'noTelepon': noTelepon,
        'email': email,
        'noRekening': noRekening,
        'namaBank': namaBank,
        'namaPemilikRekening': namaPemilikRekening,
        'gajiPokok': gajiPokok,
        'isActive': isActive ?? true,
      };

      final response = await ApiService.put(
        endpoint: ApiConfig.karyawanById(id),
        body: data,
        token: token,
      );

      return response;
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan: ${e.toString()}',
      };
    }
  }

  // Delete Karyawan
  static Future<Map<String, dynamic>> deleteKaryawan(int id) async {
    try {
      final token = await AuthService.getToken();

      if (token == null) {
        return {
          'success': false,
          'message': 'Token tidak ditemukan, silakan login',
        };
      }

      final response = await ApiService.delete(
        endpoint: ApiConfig.karyawanById(id),
        token: token,
      );

      return response;
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan: ${e.toString()}',
      };
    }
  }

  // Search Karyawan
  static Future<Map<String, dynamic>> searchKaryawan(String keyword) async {
    try {
      final token = await AuthService.getToken();

      if (token == null) {
        return {
          'success': false,
          'message': 'Token tidak ditemukan, silakan login',
        };
      }

      // MockAPI mendukung query parameter untuk search
      final response = await ApiService.get(
        endpoint: '${ApiConfig.karyawan}?search=$keyword',
        token: token,
      );

      if (response['success']) {
        final List<dynamic> data = response['data'];
        
        // Filter manual jika MockAPI tidak support search
        final filtered = data.where((karyawan) {
          final nama = karyawan['nama'].toString().toLowerCase();
          final jabatan = karyawan['jabatan'].toString().toLowerCase();
          final searchKey = keyword.toLowerCase();
          
          return nama.contains(searchKey) || jabatan.contains(searchKey);
        }).toList();

        final List<KaryawanModel> karyawanList = filtered
            .map((json) => KaryawanModel.fromJson(json))
            .toList();

        return {
          'success': true,
          'data': karyawanList,
          'message': 'Berhasil mencari karyawan',
        };
      }

      return response;
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan: ${e.toString()}',
      };
    }
  }
}