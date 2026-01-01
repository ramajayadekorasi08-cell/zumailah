import '../models/pembayaran_gaji_model.dart';
import 'auth_service.dart';
import 'mock_api_service.dart';

class PembayaranGajiService {
  // Get All Pembayaran
  static Future<Map<String, dynamic>> getAllPembayaran() async {
    try {
      final token = await AuthService.getToken();

      if (token == null) {
        return {
          'success': false,
          'message': 'Token tidak ditemukan, silakan login',
        };
      }

      final response = await MockApiService.getAllPembayaran();

      if (response['success']) {
        final List<dynamic> data = response['data'];
        final List<PembayaranGajiModel> pembayaranList = data
            .map((json) => PembayaranGajiModel.fromJson(json))
            .toList();

        // Sort by tanggal bayar (terbaru di atas)
        pembayaranList.sort((a, b) => b.tanggalBayar.compareTo(a.tanggalBayar));

        return {
          'success': true,
          'data': pembayaranList,
          'message': 'Berhasil mengambil data pembayaran',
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

  // Get Pembayaran by Karyawan
  static Future<Map<String, dynamic>> getPembayaranByKaryawan(int idKaryawan) async {
    try {
      final token = await AuthService.getToken();

      if (token == null) {
        return {
          'success': false,
          'message': 'Token tidak ditemukan, silakan login',
        };
      }

      final response = await MockApiService.getPembayaranByKaryawan(idKaryawan);

      if (response['success']) {
        final List<dynamic> data = response['data'];
        final List<PembayaranGajiModel> pembayaranList = data
            .map((json) => PembayaranGajiModel.fromJson(json))
            .toList();

        // Sort by tanggal bayar (terbaru di atas)
        pembayaranList.sort((a, b) => b.tanggalBayar.compareTo(a.tanggalBayar));

        return {
          'success': true,
          'data': pembayaranList,
          'message': 'Berhasil mengambil riwayat pembayaran karyawan',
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

  // Proses Pembayaran Gaji (Otomatis Transfer)
  static Future<Map<String, dynamic>> prosesPembayaranGaji({
    required int idKaryawan,
    required String namaKaryawan,
    required String periode,
    required double gajiPokok,
    double bonus = 0,
    double potongan = 0,
    required DateTime tanggalBayar,
    required String metodePembayaran,
    required String noRekening,
    required String namaBank,
    String? keterangan,
  }) async {
    try {
      final token = await AuthService.getToken();

      if (token == null) {
        return {
          'success': false,
          'message': 'Token tidak ditemukan, silakan login',
        };
      }

      final totalGaji = gajiPokok + bonus - potongan;

      final data = {
        'idKaryawan': idKaryawan,
        'namaKaryawan': namaKaryawan,
        'periode': periode,
        'gajiPokok': gajiPokok,
        'bonus': bonus,
        'potongan': potongan,
        'totalGaji': totalGaji,
        'tanggalBayar': tanggalBayar.toIso8601String(),
        'statusPembayaran': 'proses',
        'metodePembayaran': metodePembayaran,
        'noRekening': noRekening,
        'namaBank': namaBank,
        'keterangan': keterangan,
      };

      // Proses pembayaran (simulasi transfer otomatis)
      final response = await MockApiService.prosesPembayaran(data);

      return response;
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan: ${e.toString()}',
      };
    }
  }

  // Delete Pembayaran
  static Future<Map<String, dynamic>> deletePembayaran(int id) async {
    try {
      final token = await AuthService.getToken();

      if (token == null) {
        return {
          'success': false,
          'message': 'Token tidak ditemukan, silakan login',
        };
      }

      final response = await MockApiService.deletePembayaran(id);

      return response;
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan: ${e.toString()}',
      };
    }
  }

  // Get Statistik Pembayaran
  static Future<Map<String, dynamic>> getStatistikPembayaran() async {
    try {
      final token = await AuthService.getToken();

      if (token == null) {
        return {
          'success': false,
          'message': 'Token tidak ditemukan, silakan login',
        };
      }

      final response = await MockApiService.getAllPembayaran();

      if (response['success']) {
        final List<dynamic> data = response['data'];
        
        double totalDibayar = 0;
        int jumlahBerhasil = 0;
        int jumlahGagal = 0;
        int jumlahPending = 0;

        for (var pembayaran in data) {
          if (pembayaran['statusPembayaran'] == 'berhasil') {
            totalDibayar += (pembayaran['totalGaji'] as num).toDouble();
            jumlahBerhasil++;
          } else if (pembayaran['statusPembayaran'] == 'gagal') {
            jumlahGagal++;
          } else {
            jumlahPending++;
          }
        }

        return {
          'success': true,
          'data': {
            'total_dibayar': totalDibayar,
            'jumlah_berhasil': jumlahBerhasil,
            'jumlah_gagal': jumlahGagal,
            'jumlah_pending': jumlahPending,
            'total_transaksi': data.length,
          },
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