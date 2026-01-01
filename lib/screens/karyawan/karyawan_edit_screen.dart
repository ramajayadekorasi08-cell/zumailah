import 'package:flutter/material.dart';
import '../../models/karyawan_model.dart';
import '../../services/karyawan_service.dart';

class KaryawanEditScreen extends StatefulWidget {
  final KaryawanModel karyawan;

  const KaryawanEditScreen({
    super.key,
    required this.karyawan,
  });

  @override
  State<KaryawanEditScreen> createState() => _KaryawanEditScreenState();
}

class _KaryawanEditScreenState extends State<KaryawanEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaController;
  late TextEditingController _jabatanController;
  late TextEditingController _noTeleponController;
  late TextEditingController _emailController;
  late TextEditingController _noRekeningController;
  late TextEditingController _namaPemilikRekeningController;
  late TextEditingController _gajiPokokController;

  late String _selectedBank;
  final List<String> _bankList = [
    'BCA',
    'Mandiri',
    'BRI',
    'BNI',
    'CIMB Niaga',
    'Danamon',
    'Permata',
    'BTPN',
    'Bank Mega',
    'Bank Syariah Indonesia (BSI)',
  ];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    _namaController = TextEditingController(text: widget.karyawan.nama);
    _jabatanController = TextEditingController(text: widget.karyawan.jabatan);
    _noTeleponController = TextEditingController(text: widget.karyawan.noTelepon);
    _emailController = TextEditingController(text: widget.karyawan.email);
    _noRekeningController = TextEditingController(text: widget.karyawan.noRekening);
    _namaPemilikRekeningController = TextEditingController(text: widget.karyawan.namaPemilikRekening);
    _gajiPokokController = TextEditingController(text: widget.karyawan.gajiPokok.toString());
    _selectedBank = widget.karyawan.namaBank;
  }

  @override
  void dispose() {
    _namaController.dispose();
    _jabatanController.dispose();
    _noTeleponController.dispose();
    _emailController.dispose();
    _noRekeningController.dispose();
    _namaPemilikRekeningController.dispose();
    _gajiPokokController.dispose();
    super.dispose();
  }

  Future<void> _handleUpdate() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final result = await KaryawanService.updateKaryawan(
        id: widget.karyawan.id!,
        nama: _namaController.text.trim(),
        jabatan: _jabatanController.text.trim(),
        noTelepon: _noTeleponController.text.trim(),
        email: _emailController.text.trim(),
        noRekening: _noRekeningController.text.trim(),
        namaBank: _selectedBank,
        namaPemilikRekening: _namaPemilikRekeningController.text.trim(),
        gajiPokok: double.parse(_gajiPokokController.text),
      );

      setState(() => _isLoading = false);

      if (!mounted) return;

      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Karyawan berhasil diupdate'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true); // Return true untuk refresh
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Gagal update karyawan'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _formatCurrency(String value) {
    if (value.isEmpty) return '';
    final number = int.tryParse(value.replaceAll('.', '')) ?? 0;
    return number.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Edit Karyawan'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Info Card
            Container(
              padding: const EdgeInsets.all(15),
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
                      'Edit data karyawan: ${widget.karyawan.nama}',
                      style: TextStyle(
                        color: Colors.blue[700],
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Section: Data Pribadi
            _buildSectionTitle('Data Pribadi', Icons.person),
            const SizedBox(height: 12),

            _buildTextField(
              controller: _namaController,
              label: 'Nama Lengkap',
              hint: 'Masukkan nama lengkap',
              icon: Icons.person,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Nama tidak boleh kosong';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            _buildTextField(
              controller: _jabatanController,
              label: 'Jabatan',
              hint: 'Masukkan jabatan',
              icon: Icons.work,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Jabatan tidak boleh kosong';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            _buildTextField(
              controller: _noTeleponController,
              label: 'No. Telepon',
              hint: '08xxxxxxxxxx',
              icon: Icons.phone,
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'No. telepon tidak boleh kosong';
                }
                if (!RegExp(r'^08[0-9]{8,11}$').hasMatch(value)) {
                  return 'Format no. telepon tidak valid';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            _buildTextField(
              controller: _emailController,
              label: 'Email',
              hint: 'example@email.com',
              icon: Icons.email,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Email tidak boleh kosong';
                }
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                  return 'Format email tidak valid';
                }
                return null;
              },
            ),

            const SizedBox(height: 24),

            // Section: Data Rekening
            _buildSectionTitle('Data Rekening', Icons.account_balance),
            const SizedBox(height: 12),

            _buildDropdownField(
              value: _selectedBank,
              label: 'Nama Bank',
              icon: Icons.account_balance,
              items: _bankList,
              onChanged: (value) {
                setState(() => _selectedBank = value!);
              },
            ),

            const SizedBox(height: 16),

            _buildTextField(
              controller: _noRekeningController,
              label: 'No. Rekening',
              hint: 'Masukkan nomor rekening',
              icon: Icons.credit_card,
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'No. rekening tidak boleh kosong';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            _buildTextField(
              controller: _namaPemilikRekeningController,
              label: 'Nama Pemilik Rekening',
              hint: 'Sesuai nama di rekening',
              icon: Icons.person_outline,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Nama pemilik rekening tidak boleh kosong';
                }
                return null;
              },
            ),

            const SizedBox(height: 24),

            // Section: Gaji
            _buildSectionTitle('Gaji', Icons.payments),
            const SizedBox(height: 12),

            _buildTextField(
              controller: _gajiPokokController,
              label: 'Gaji Pokok',
              hint: 'Masukkan gaji pokok',
              icon: Icons.payments,
              keyboardType: TextInputType.number,
              onChanged: (value) {
                final formatted = _formatCurrency(value);
                if (formatted != value) {
                  _gajiPokokController.value = TextEditingValue(
                    text: formatted,
                    selection: TextSelection.collapsed(offset: formatted.length),
                  );
                }
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Gaji pokok tidak boleh kosong';
                }
                final number = int.tryParse(value.replaceAll('.', ''));
                if (number == null || number <= 0) {
                  return 'Gaji harus berupa angka valid';
                }
                return null;
              },
            ),

            const SizedBox(height: 32),

            // Update Button
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _handleUpdate,
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.update),
                label: Text(_isLoading ? 'Mengupdate...' : 'Update Karyawan'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Cancel Button
            SizedBox(
              height: 50,
              child: OutlinedButton.icon(
                onPressed: _isLoading ? null : () => Navigator.pop(context),
                icon: const Icon(Icons.cancel),
                label: const Text('Batal'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.grey[700],
                  side: BorderSide(color: Colors.grey[400]!),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: Colors.blue[700]),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: Colors.grey[600]),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.blue[700]!, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String value,
    required String label,
    required IconData icon,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: Colors.grey[600]),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.blue[700]!, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          items: items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}