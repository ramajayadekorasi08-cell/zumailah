import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/karyawan_model.dart';
import '../../services/karyawan_service.dart';
import 'karyawan_add_screen.dart';
import 'karyawan_edit_screen.dart';
import 'karyawan_detail_screen.dart';

class KaryawanListScreen extends StatefulWidget {
  const KaryawanListScreen({super.key});

  @override
  State<KaryawanListScreen> createState() => _KaryawanListScreenState();
}

class _KaryawanListScreenState extends State<KaryawanListScreen> {
  List<KaryawanModel> _karyawanList = [];
  List<KaryawanModel> _filteredKaryawanList = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadKaryawan();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadKaryawan() async {
    // ✅ Cek mounted sebelum setState pertama
    if (!mounted) return;
    
    setState(() => _isLoading = true);

    final result = await KaryawanService.getAllKaryawan();

    // ✅ Cek mounted setelah operasi async selesai
    if (!mounted) return;

    setState(() {
      if (result['success']) {
        _karyawanList = result['data'] as List<KaryawanModel>;
        _filteredKaryawanList = _karyawanList;
      }
      _isLoading = false;
    });

    // ✅ Cek mounted sebelum menggunakan context
    if (!result['success'] && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Gagal memuat data'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _searchKaryawan(String query) {
    // ✅ Cek mounted sebelum setState
    if (!mounted) return;
    
    if (query.isEmpty) {
      setState(() {
        _filteredKaryawanList = _karyawanList;
      });
    } else {
      setState(() {
        _filteredKaryawanList = _karyawanList.where((karyawan) {
          final nama = karyawan.nama.toLowerCase();
          final jabatan = karyawan.jabatan.toLowerCase();
          final searchLower = query.toLowerCase();
          return nama.contains(searchLower) || jabatan.contains(searchLower);
        }).toList();
      });
    }
  }

  Future<void> _handleDelete(KaryawanModel karyawan) async {
    // ✅ Cek mounted sebelum showDialog
    if (!mounted) return;
    
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('Konfirmasi Hapus'),
        content: Text('Apakah Anda yakin ingin menghapus karyawan ${karyawan.nama}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    // ✅ Cek mounted setelah dialog ditutup
    if (confirm != true || !mounted) return;

    final result = await KaryawanService.deleteKaryawan(karyawan.id!);

    // ✅ Cek mounted setelah operasi async
    if (!mounted) return;

    if (result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Karyawan berhasil dihapus'),
          backgroundColor: Colors.green,
        ),
      );
      _loadKaryawan();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Gagal menghapus karyawan'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _formatCurrency(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Data Karyawan',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    IconButton(
                      onPressed: _loadKaryawan,
                      icon: Icon(Icons.refresh, color: Colors.blue[700]),
                      tooltip: 'Refresh',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  onChanged: _searchKaryawan,
                  decoration: InputDecoration(
                    hintText: 'Cari nama atau jabatan...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _searchKaryawan('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Info Card
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue[700]),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Total: ${_filteredKaryawanList.length} karyawan',
                    style: TextStyle(
                      color: Colors.blue[700],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // List Karyawan
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredKaryawanList.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: _loadKaryawan,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                          itemCount: _filteredKaryawanList.length,
                          itemBuilder: (context, index) {
                            final karyawan = _filteredKaryawanList[index];
                            return _buildKaryawanCard(karyawan);
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const KaryawanAddScreen()),
          );
          // ✅ Cek mounted setelah navigation
          if (result == true && mounted) {
            _loadKaryawan();
          }
        },
        backgroundColor: Colors.blue[700],
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }

  Widget _buildKaryawanCard(KaryawanModel karyawan) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: InkWell(
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => KaryawanDetailScreen(karyawan: karyawan),
            ),
          );
          // ✅ Cek mounted setelah navigation
          if (result == true && mounted) {
            _loadKaryawan();
          }
        },
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.person,
                      color: Colors.blue[700],
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          karyawan.nama,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.work, size: 14, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              karyawan.jabatan,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton(
                    icon: const Icon(Icons.more_vert),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'detail',
                        child: Row(
                          children: [
                            Icon(Icons.info, color: Colors.blue),
                            SizedBox(width: 8),
                            Text('Detail'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, color: Colors.orange),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Hapus'),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) async {
                      if (value == 'detail') {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => KaryawanDetailScreen(karyawan: karyawan),
                          ),
                        );
                        // ✅ Cek mounted setelah navigation
                        if (result == true && mounted) {
                          _loadKaryawan();
                        }
                      } else if (value == 'edit') {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => KaryawanEditScreen(karyawan: karyawan),
                          ),
                        );
                        // ✅ Cek mounted setelah navigation
                        if (result == true && mounted) {
                          _loadKaryawan();
                        }
                      } else if (value == 'delete') {
                        _handleDelete(karyawan);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(color: Colors.grey[200]),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildInfoItem(
                      Icons.phone,
                      karyawan.noTelepon,
                    ),
                  ),
                  Expanded(
                    child: _buildInfoItem(
                      Icons.account_balance,
                      karyawan.namaBank ?? '-',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.payments, color: Colors.green[700], size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Gaji: ${_formatCurrency(karyawan.gajiPokok)}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 100, color: Colors.grey[300]),
          const SizedBox(height: 20),
          Text(
            'Belum ada data karyawan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Tap tombol + untuk menambah karyawan',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}