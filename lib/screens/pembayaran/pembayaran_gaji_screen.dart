import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/karyawan_service.dart';
import '../../services/pembayaran_gaji_service.dart';
import '../../models/karyawan_model.dart';

class PembayaranGajiScreen extends StatefulWidget {
  const PembayaranGajiScreen({super.key});

  @override
  State<PembayaranGajiScreen> createState() => _PembayaranGajiScreenState();
}

class _PembayaranGajiScreenState extends State<PembayaranGajiScreen> {
  int _selectedTab = 0; // 0 = Proses Pembayaran, 1 = Riwayat
  bool _isLoading = false;
  List<KaryawanModel> _karyawanList = [];
  List<dynamic> _riwayatPembayaran = [];
  List<bool> _selectedKaryawan = [];
  
  // Untuk input periode
  final _periodeController = TextEditingController(
    text: DateFormat('MMMM yyyy').format(DateTime.now()),
  );

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _periodeController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    if (_selectedTab == 0) {
      await _loadKaryawan();
    } else {
      await _loadRiwayat();
    }

    setState(() => _isLoading = false);
  }

  Future<void> _loadKaryawan() async {
    try {
      final result = await KaryawanService.getAllKaryawan();
      if (result['success']) {
        setState(() {
          _karyawanList = (result['data'] as List<KaryawanModel>);
          _selectedKaryawan = List.filled(_karyawanList.length, false);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading karyawan: $e')),
        );
      }
    }
  }

  Future<void> _loadRiwayat() async {
    try {
      final result = await PembayaranGajiService.getAllPembayaran();
      if (result['success']) {
        setState(() {
          _riwayatPembayaran = result['data'] ?? [];
        });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result['message'] ?? 'Error loading riwayat')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Terjadi kesalahan: $e')),
        );
      }
    }
  }

  Future<void> _prosesPembayaran(KaryawanModel karyawan, int index) async {
    // Validasi data karyawan
    if (karyawan.noRekening == null || karyawan.noRekening!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nomor rekening karyawan belum diisi'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (karyawan.namaBank == null || karyawan.namaBank!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama bank karyawan belum diisi'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Konfirmasi pembayaran
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Pembayaran'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nama: ${karyawan.nama}'),
            const SizedBox(height: 8),
            Text('Jabatan: ${karyawan.jabatan}'),
            const SizedBox(height: 8),
            Text('Bank: ${karyawan.namaBank}'),
            const SizedBox(height: 8),
            Text('No. Rek: ${karyawan.noRekening}'),
            const SizedBox(height: 8),
            Text(
              'Gaji: ${_formatCurrency(karyawan.gajiPokok)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 8),
            Text('Periode: ${_periodeController.text}'),
            const SizedBox(height: 16),
            const Text(
              'Transfer gaji akan diproses ke rekening karyawan. Lanjutkan?',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Proses Transfer'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    // Show loading
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    // Proses pembayaran menggunakan service yang sesuai
    final result = await PembayaranGajiService.prosesPembayaranGaji(
      idKaryawan: karyawan.id ?? 0,
      namaKaryawan: karyawan.nama,
      periode: _periodeController.text,
      gajiPokok: _parseToDouble(karyawan.gajiPokok),
      bonus: 0,
      potongan: 0,
      tanggalBayar: DateTime.now(),
      metodePembayaran: 'transfer_bank',
      noRekening: karyawan.noRekening!,
      namaBank: karyawan.namaBank!,
      keterangan: 'Pembayaran gaji periode ${_periodeController.text}',
    );

    if (!mounted) return;
    Navigator.pop(context); // Close loading

    // Show result
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              result['success'] ? Icons.check_circle : Icons.error,
              color: result['success'] ? Colors.green : Colors.red,
            ),
            const SizedBox(width: 10),
            Text(result['success'] ? 'Berhasil' : 'Gagal'),
          ],
        ),
        content: Text(result['message'] ?? 'Terjadi kesalahan'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              if (result['success']) {
                _loadKaryawan();
              }
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _prosesPembayaranMassal() async {
    final selectedList = <KaryawanModel>[];
    for (int i = 0; i < _karyawanList.length; i++) {
      if (_selectedKaryawan[i]) {
        selectedList.add(_karyawanList[i]);
      }
    }

    if (selectedList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih minimal 1 karyawan'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Validasi semua karyawan punya rekening
    final invalidKaryawan = selectedList.where(
      (k) => k.noRekening == null || k.noRekening!.isEmpty || 
             k.namaBank == null || k.namaBank!.isEmpty
    ).toList();

    if (invalidKaryawan.isNotEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Data Tidak Lengkap'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Karyawan berikut belum memiliki data rekening:'),
              const SizedBox(height: 10),
              ...invalidKaryawan.map((k) => Text('• ${k.nama}')),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    final totalGaji = selectedList.fold<double>(
      0,
      (sum, k) => sum + _parseToDouble(k.gajiPokok),
    );

    // Konfirmasi
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Pembayaran Massal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Jumlah Karyawan: ${selectedList.length}'),
            const SizedBox(height: 8),
            Text('Periode: ${_periodeController.text}'),
            const SizedBox(height: 8),
            Text(
              'Total Pembayaran: ${_formatCurrency(totalGaji)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Transfer gaji akan diproses ke rekening masing-masing karyawan. Lanjutkan?',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Proses Semua'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    // Show loading
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    int berhasil = 0;
    int gagal = 0;

    for (var karyawan in selectedList) {
      final result = await PembayaranGajiService.prosesPembayaranGaji(
        idKaryawan: karyawan.id ?? 0,
        namaKaryawan: karyawan.nama,
        periode: _periodeController.text,
        gajiPokok: _parseToDouble(karyawan.gajiPokok),
        bonus: 0,
        potongan: 0,
        tanggalBayar: DateTime.now(),
        metodePembayaran: 'transfer_bank',
        noRekening: karyawan.noRekening!,
        namaBank: karyawan.namaBank!,
        keterangan: 'Pembayaran gaji periode ${_periodeController.text}',
      );

      if (result['success']) {
        berhasil++;
      } else {
        gagal++;
      }
    }

    if (!mounted) return;
    Navigator.pop(context); // Close loading

    // Show result
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hasil Pembayaran Massal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green),
                const SizedBox(width: 8),
                Text('Berhasil: $berhasil'),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.error, color: Colors.red),
                const SizedBox(width: 8),
                Text('Gagal: $gagal'),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Total Dibayar: ${_formatCurrency(berhasil * _parseToDouble(selectedList.first.gajiPokok))}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _loadKaryawan();
              setState(() {
                _selectedKaryawan = List.filled(_karyawanList.length, false);
              });
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildTabBar(),
        if (_selectedTab == 0) _buildPeriodeInput(),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _selectedTab == 0
                  ? _buildPembayaranTab()
                  : _buildRiwayatTab(),
        ),
      ],
    );
  }

  Widget _buildPeriodeInput() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.calendar_today, color: Colors.blue[700], size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _periodeController,
              decoration: InputDecoration(
                labelText: 'Periode Pembayaran',
                labelStyle: TextStyle(color: Colors.blue[700]),
                border: InputBorder.none,
                isDense: true,
              ),
              readOnly: true,
              onTap: _selectPeriode,
            ),
          ),
          IconButton(
            icon: Icon(Icons.edit, color: Colors.blue[700], size: 20),
            onPressed: _selectPeriode,
          ),
        ],
      ),
    );
  }

  Future<void> _selectPeriode() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      helpText: 'Pilih Periode Pembayaran',
    );

    if (picked != null) {
      setState(() {
        _periodeController.text = DateFormat('MMMM yyyy').format(picked);
      });
    }
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => _selectedTab = 0);
                _loadData();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: BoxDecoration(
                  color: _selectedTab == 0 ? Colors.blue[700] : Colors.transparent,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  'Proses Pembayaran',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _selectedTab == 0 ? Colors.white : Colors.grey[600],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => _selectedTab = 1);
                _loadData();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: BoxDecoration(
                  color: _selectedTab == 1 ? Colors.blue[700] : Colors.transparent,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  'Riwayat',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _selectedTab == 1 ? Colors.white : Colors.grey[600],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPembayaranTab() {
    if (_karyawanList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 100, color: Colors.grey[300]),
            const SizedBox(height: 20),
            Text(
              'Tidak ada data karyawan',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
          ],
        ),
      );
    }

    final hasSelected = _selectedKaryawan.any((selected) => selected);

    return Column(
      children: [
        if (hasSelected)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: ElevatedButton.icon(
              onPressed: _prosesPembayaranMassal,
              icon: const Icon(Icons.payment),
              label: Text(
                'Bayar ${_selectedKaryawan.where((s) => s).length} Karyawan',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadKaryawan,
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _karyawanList.length,
              itemBuilder: (context, index) {
                final karyawan = _karyawanList[index];
                return _buildKaryawanCard(karyawan, index);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKaryawanCard(KaryawanModel karyawan, int index) {
    final hasRekening = karyawan.noRekening != null && 
                        karyawan.noRekening!.isNotEmpty &&
                        karyawan.namaBank != null &&
                        karyawan.namaBank!.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: _selectedKaryawan[index] 
              ? Colors.blue 
              : Colors.grey[300]!,
          width: _selectedKaryawan[index] ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.all(15),
            leading: Checkbox(
              value: _selectedKaryawan[index],
              onChanged: hasRekening ? (value) {
                setState(() {
                  _selectedKaryawan[index] = value ?? false;
                });
              } : null,
            ),
            title: Text(
              karyawan.nama,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 5),
                Text(
                  karyawan.jabatan,
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 5),
                if (hasRekening) ...[
                  Text(
                    '${karyawan.namaBank} - ${karyawan.noRekening}',
                    style: TextStyle(
                      color: Colors.blue[700],
                      fontSize: 12,
                    ),
                  ),
                ] else ...[
                  const Text(
                    '⚠️ Data rekening belum lengkap',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _formatCurrency(karyawan.gajiPokok),
                    style: TextStyle(
                      color: Colors.green[700],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            trailing: hasRekening ? IconButton(
              onPressed: () => _prosesPembayaran(karyawan, index),
              icon: const Icon(Icons.payment, color: Colors.blue),
              tooltip: 'Bayar Sekarang',
            ) : null,
          ),
        ],
      ),
    );
  }

  Widget _buildRiwayatTab() {
    if (_riwayatPembayaran.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 100, color: Colors.grey[300]),
            const SizedBox(height: 20),
            Text(
              'Belum ada riwayat pembayaran',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadRiwayat,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _riwayatPembayaran.length,
        itemBuilder: (context, index) {
          final pembayaran = _riwayatPembayaran[index];
          return _buildRiwayatCard(pembayaran);
        },
      ),
    );
  }

  Widget _buildRiwayatCard(dynamic pembayaran) {
    try {
      // Handle both Model object and Map with safe parsing
      final statusPembayaran = _parseString(pembayaran is Map 
          ? pembayaran['statusPembayaran'] ?? pembayaran['status'] 
          : pembayaran.statusPembayaran);
      
      final namaKaryawan = _parseString(pembayaran is Map 
          ? pembayaran['namaKaryawan'] ?? pembayaran['karyawan_nama'] 
          : pembayaran.namaKaryawan);
      
      final periode = _parseString(pembayaran is Map 
          ? pembayaran['periode'] 
          : pembayaran.periode);
      
      // PERBAIKAN UTAMA: Parse totalGaji dengan aman
      final totalGaji = _parseToDouble(pembayaran is Map 
          ? pembayaran['totalGaji'] ?? pembayaran['jumlah'] ?? 0
          : pembayaran.totalGaji ?? 0);
      
      // Parse tanggal dengan aman
      DateTime tanggalBayar;
      try {
        if (pembayaran is Map) {
          final dateStr = pembayaran['tanggalBayar'] ?? pembayaran['created_at'];
          tanggalBayar = dateStr != null ? DateTime.parse(dateStr.toString()) : DateTime.now();
        } else {
          tanggalBayar = pembayaran.tanggalBayar ?? DateTime.now();
        }
      } catch (e) {
        tanggalBayar = DateTime.now();
      }
      
      final keterangan = _parseString(pembayaran is Map 
          ? pembayaran['keterangan'] 
          : pembayaran.keterangan);
      
      final isSuccess = statusPembayaran == 'berhasil';
      final isPending = statusPembayaran == 'proses' || statusPembayaran == 'pending';

      return Container(
        margin: const EdgeInsets.only(bottom: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.grey[300]!),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(15),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isSuccess 
                  ? Colors.green[50] 
                  : isPending 
                      ? Colors.orange[50] 
                      : Colors.red[50],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isSuccess 
                  ? Icons.check_circle 
                  : isPending 
                      ? Icons.schedule 
                      : Icons.error,
              color: isSuccess 
                  ? Colors.green 
                  : isPending 
                      ? Colors.orange 
                      : Colors.red,
              size: 30,
            ),
          ),
          title: Text(
            namaKaryawan.isNotEmpty ? namaKaryawan : '-',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 5),
              Text(
                'Periode: ${periode.isNotEmpty ? periode : '-'}',
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
              const SizedBox(height: 5),
              Text(
                _formatCurrency(totalGaji),
                style: TextStyle(
                  color: isSuccess 
                      ? Colors.green[700] 
                      : isPending 
                          ? Colors.orange[700] 
                          : Colors.red[700],
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                DateFormat('dd MMM yyyy, HH:mm').format(tanggalBayar),
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
              const SizedBox(height: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isSuccess 
                      ? Colors.green[50] 
                      : isPending 
                          ? Colors.orange[50] 
                          : Colors.red[50],
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  isSuccess 
                      ? 'Berhasil' 
                      : isPending 
                          ? 'Diproses' 
                          : 'Gagal',
                  style: TextStyle(
                    color: isSuccess 
                        ? Colors.green[700] 
                        : isPending 
                            ? Colors.orange[700] 
                            : Colors.red[700],
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (keterangan.isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  keterangan,
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 11,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    } catch (e) {
      // Return error card if parsing fails
      return Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.red[50],
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.red[300]!),
        ),
        child: Row(
          children: [
            const Icon(Icons.error, color: Colors.red),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Error parsing data: $e',
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      );
    }
  }

  // HELPER FUNCTIONS - PERBAIKAN UTAMA
  
  /// Parse any value to double safely
  double _parseToDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      // Remove currency symbols and spaces
      final cleaned = value.replaceAll(RegExp(r'[^0-9.-]'), '');
      return double.tryParse(cleaned) ?? 0.0;
    }
    return 0.0;
  }
  
  /// Parse any value to String safely
  String _parseString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  /// Format currency with robust null handling
  String _formatCurrency(dynamic amount) {
    final value = _parseToDouble(amount);
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(value);
  }
}
