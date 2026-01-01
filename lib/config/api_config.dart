class ApiConfig {
  // Ganti dengan URL MockAPI Anda
  static const String baseUrl = 'https://695498821cd5294d2c7cfbb2.mockapi.io';
  
  // Endpoints
  static const String karyawan = '/karyawan';
  static const String pembayaranGaji = '/pembayaran_gaji';
  
  // By ID
  static String karyawanById(int id) => '/karyawan/$id';
  static String pembayaranGajiById(int id) => '/pembayaran_gaji/$id';
  static String pembayaranByKaryawan(int idKaryawan) => '/pembayaran_gaji?idKaryawan=$idKaryawan';
}