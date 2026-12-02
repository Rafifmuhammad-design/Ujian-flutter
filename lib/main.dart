import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const KalkulatorZakatApp());
}

class KalkulatorZakatApp extends StatelessWidget {
  const KalkulatorZakatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kalkulator Zakat',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4A7C59), // Sage Green
          primary: const Color(0xFF4A7C59),
          secondary: const Color(0xFF8FB996),
          surface: const Color(0xFFF7FBF9),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF4A7C59),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const HomePage(),
    );
  }
}

// Model Data untuk Riwayat Perhitungan
class RiwayatZakat {
  final String jenis;
  final String detailInput;
  final String hasil;
  final String status;
  final DateTime waktu;

  RiwayatZakat({
    required this.jenis,
    required this.detailInput,
    required this.hasil,
    required this.status,
    required this.waktu,
  });
}

// Helper Format Rupiah Sederhana (Tanpa Package Eksternal)
String formatRupiah(double angka) {
  String str = angka.toStringAsFixed(0);
  String result = '';
  int count = 0;
  for (int i = str.length - 1; i >= 0; i--) {
    result = str[i] + result;
    count++;
    if (count % 3 == 0 && i != 0) {
      result = '.$result';
    }
  }
  return 'Rp $result';
}

// ==========================================
// HALAMAN 1: PILIH JENIS PERHITUNGAN & RIWAYAT
// ==========================================
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // List untuk menyimpan riwayat perhitungan selama aplikasi berjalan
  final List<RiwayatZakat> _daftarRiwayat = [];

  void _tambahRiwayat(RiwayatZakat item) {
    setState(() {
      _daftarRiwayat.insert(0, item); // Masukkan ke urutan paling atas
    });
  }

  void _hapusRiwayat() {
    setState(() {
      _daftarRiwayat.clear();
    });
  }

  void _bukaHalamanInput(String jenisZakat) async {
    final hasilBaru = await Navigator.push<RiwayatZakat>(
      context,
      MaterialPageRoute(
        builder: (context) => InputZakatPage(jenisZakat: jenisZakat),
      ),
    );

    if (hasilBaru != null) {
      _tambahRiwayat(hasilBaru);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Kalkulator Zakat & Fidyah',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4A7C59), Color(0xFF689F77)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pilih Jenis Perhitungan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Hitung kewajiban zakat dan fidyah dengan mudah dan akurat.',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3 Kartu Pilihan Jenis Zakat
            _buildMenuCard(
              title: 'Zakat Penghasilan',
              subtitle: '2,5% dari total penghasilan bulanan (Nisab setara 85g emas)',
              icon: Icons.account_balance_wallet,
              onTap: () => _bukaHalamanInput('Zakat Penghasilan'),
            ),
            _buildMenuCard(
              title: 'Zakat Emas',
              subtitle: '2,5% dari simpanan emas yang mencapai nisab (85 gram)',
              icon: Icons.monetization_on,
              onTap: () => _bukaHalamanInput('Zakat Emas'),
            ),
            _buildMenuCard(
              title: 'Fidyah',
              subtitle: 'Pengganti puasa yang ditinggalkan (per hari x harga makan)',
              icon: Icons.rice_bowl,
              onTap: () => _bukaHalamanInput('Fidyah'),
            ),

            const SizedBox(height: 20),

            // Header Bagian Riwayat
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Riwayat Perhitungan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                if (_daftarRiwayat.isNotEmpty)
                  TextButton.icon(
                    onPressed: _hapusRiwayat,
                    icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                    label: const Text('Hapus Semua', style: TextStyle(color: Colors.red)),
                  ),
              ],
            ),
            const Divider(),

            // List Riwayat Perhitungan
            Expanded(
              child: _daftarRiwayat.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.history, size: 48, color: Colors.grey),
                          SizedBox(height: 8),
                          Text(
                            'Belum ada riwayat perhitungan.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _daftarRiwayat.length,
                      itemBuilder: (context, index) {
                        final item = _daftarRiwayat[index];
                        final jam =
                            '${item.waktu.hour.toString().padLeft(2, '0')}:${item.waktu.minute.toString().padLeft(2, '0')}';

                        return Card(
                          elevation: 1,
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFFE3F1E8),
                              child: Icon(
                                item.jenis == 'Zakat Penghasilan'
                                    ? Icons.account_balance_wallet
                                    : item.jenis == 'Zakat Emas'
                                        ? Icons.monetization_on
                                        : Icons.rice_bowl,
                                color: const Color(0xFF4A7C59),
                              ),
                            ),
                            title: Text(
                              '${item.jenis} • $jam',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.detailInput, style: const TextStyle(fontSize: 12)),
                                const SizedBox(height: 2),
                                Text(
                                  item.status,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: item.status.contains('Wajib')
                                        ? Colors.green[700]
                                        : Colors.orange[800],
                                  ),
                                ),
                              ],
                            ),
                            trailing: Text(
                              item.hasil,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Color(0xFF4A7C59),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFE3F1E8),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: const Color(0xFF4A7C59), size: 28),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}

// ==========================================
// HALAMAN 2: INPUT & VALIDASI
// ==========================================
class InputZakatPage extends StatefulWidget {
  final String jenisZakat;

  const InputZakatPage({super.key, required this.jenisZakat});

  @override
  State<InputZakatPage> createState() => _InputZakatPageState();
}

class _InputZakatPageState extends State<InputZakatPage> {
  final _formKey = GlobalKey<FormState>();

  // Controller Input
  final _input1Controller = TextEditingController();
  final _input2Controller = TextEditingController();

  // Asumsi harga emas per gram saat ini (Rp 1.400.000)
  final double _hargaEmasPerGram = 1400000;

  double? _hasilZakat;
  String _statusKewajiban = '';
  String _detailRingkasan = '';

  @override
  void initState() {
    super.initState();
    // Isi default harga makan per hari untuk Fidyah agar memudahkan user
    if (widget.jenisZakat == 'Fidyah') {
      _input2Controller.text = '45000';
    }
  }

  @override
  void dispose() {
    _input1Controller.dispose();
    _input2Controller.dispose();
    super.dispose();
  }

  void _hitungZakat() {
    // Menjalankan Validasi Form
    if (!_formKey.currentState!.validate()) return;

    double val1 = double.parse(_input1Controller.text);
    double val2 = _input2Controller.text.isEmpty ? 0 : double.parse(_input2Controller.text);

    setState(() {
      if (widget.jenisZakat == 'Zakat Penghasilan') {
        double totalPenghasilan = val1 + val2;
        // Nisab Zakat Penghasilan per bulan = (85 gram emas * harga emas) / 12 bulan
        double nisabBulanan = (85 * _hargaEmasPerGram) / 12;

        _detailRingkasan = 'Penghasilan: ${formatRupiah(totalPenghasilan)}';
        if (totalPenghasilan >= nisabBulanan) {
          _hasilZakat = totalPenghasilan * 0.025;
          _statusKewajiban = 'Wajib Zakat (Mencapai Nisab)';
        } else {
          _hasilZakat = 0;
          _statusKewajiban = 'Belum Wajib Zakat (Di bawah Nisab ${formatRupiah(nisabBulanan)})';
        }
      } else if (widget.jenisZakat == 'Zakat Emas') {
        double beratEmas = val1;
        _detailRingkasan = 'Berat Emas: ${beratEmas.toStringAsFixed(1)} gram';

        if (beratEmas >= 85) {
          _hasilZakat = (beratEmas * _hargaEmasPerGram) * 0.025;
          _statusKewajiban = 'Wajib Zakat (Mencapai Nisab 85g)';
        } else {
          _hasilZakat = 0;
          _statusKewajiban = 'Belum Wajib Zakat (Minimal 85 gram)';
        }
      } else if (widget.jenisZakat == 'Fidyah') {
        int jumlahHari = val1.toInt();
        double biayaPerHari = val2;
        _hasilZakat = jumlahHari * biayaPerHari;
        _detailRingkasan = '$jumlahHari hari x ${formatRupiah(biayaPerHari)}';
        _statusKewajiban = 'Wajib Bayar Fidyah';
      }
    });
  }

  void _simpanKeRiwayat() {
    if (_hasilZakat == null) return;

    final dataRiwayat = RiwayatZakat(
      jenis: widget.jenisZakat,
      detailInput: _detailRingkasan,
      hasil: formatRupiah(_hasilZakat!),
      status: _statusKewajiban,
      waktu: DateTime.now(),
    );

    // Kembali ke halaman utama sambil membawa data riwayat
    Navigator.pop(context, dataRiwayat);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hitung ${widget.jenisZakat}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Informasi Nisab / Ketentuan
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F1E8),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF8FB996)),
                ),
                child: Text(
                  _getInfoKetentuan(),
                  style: const TextStyle(fontSize: 13, color: Color(0xFF2D4F37)),
                ),
              ),
              const SizedBox(height: 20),

              // Input Field 1 (Dinamis sesuai jenis)
              TextFormField(
                controller: _input1Controller,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*')),
                ],
                decoration: InputDecoration(
                  labelText: _getLabelInput1(),
                  hintText: _getHintInput1(),
                  prefixIcon: Icon(_getIconInput1()),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Kolom ini wajib diisi!';
                  }
                  final number = double.tryParse(value);
                  if (number == null || number <= 0) {
                    return 'Masukkan angka yang valid lebih dari 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Input Field 2 (Hanya untuk Penghasilan & Fidyah)
              if (widget.jenisZakat != 'Zakat Emas')
                TextFormField(
                  controller: _input2Controller,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: widget.jenisZakat == 'Zakat Penghasilan'
                        ? 'Pendapatan Lain / Bonus (Opsional)'
                        : 'Biaya Makan per Hari (Rp)',
                    hintText: widget.jenisZakat == 'Zakat Penghasilan' ? '0' : '45000',
                    prefixIcon: const Icon(Icons.payments_outlined),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (value) {
                    if (widget.jenisZakat == 'Fidyah') {
                      if (value == null || value.isEmpty) {
                        return 'Biaya makan per hari wajib diisi!';
                      }
                      if (double.parse(value) <= 0) {
                        return 'Biaya harus lebih dari 0';
                      }
                    }
                    return null;
                  },
                ),

              const SizedBox(height: 24),

              // Tombol Hitung
              ElevatedButton.icon(
                onPressed: _hitungZakat,
                icon: const Icon(Icons.calculate),
                label: const Text(
                  'HITUNG SEKARANG',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A7C59),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),

              // Hasil Perhitungan
              if (_hasilZakat != null) ...[
                const SizedBox(height: 24),
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Text(
                          'Total Kewajiban Anda',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          formatRupiah(_hasilZakat!),
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF4A7C59),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: _statusKewajiban.contains('Wajib')
                                ? Colors.green[50]
                                : Colors.orange[50],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _statusKewajiban,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: _statusKewajiban.contains('Wajib')
                                  ? Colors.green[800]
                                  : Colors.orange[800],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _simpanKeRiwayat,
                            icon: const Icon(Icons.save_alt),
                            label: const Text('Simpan ke Riwayat'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF4A7C59),
                              side: const BorderSide(color: Color(0xFF4A7C59)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _getInfoKetentuan() {
    switch (widget.jenisZakat) {
      case 'Zakat Penghasilan':
        return 'Ketentuan: Kadar zakat 2,5%. Nisab setara 85 gram emas per tahun (atau sekitar Rp 9.916.667 per bulan dengan asumsi emas Rp 1.400.000/g).';
      case 'Zakat Emas':
        return 'Ketentuan: Kadar zakat 2,5%. Wajib dikeluarkan jika emas yang tersimpan mencapai nisab 85 gram (Asumsi harga emas Rp 1.400.000/g).';
      default:
        return 'Ketentuan: Fidyah dibayarkan sebesar 1 mud makanan pokok (atau setara uang makan 1 kali/hari) dikalikan jumlah hari puasa yang ditinggalkan.';
    }
  }

  String _getLabelInput1() {
    switch (widget.jenisZakat) {
      case 'Zakat Penghasilan':
        return 'Gaji / Penghasilan Bulanan (Rp)';
      case 'Zakat Emas':
        return 'Berat Emas yang Dimiliki (Gram)';
      default:
        return 'Jumlah Hari Meninggalkan Puasa';
    }
  }

  String _getHintInput1() {
    switch (widget.jenisZakat) {
      case 'Zakat Penghasilan':
        return 'Contoh: 10000000';
      case 'Zakat Emas':
        return 'Contoh: 90';
      default:
        return 'Contoh: 7';
    }
  }

  IconData _getIconInput1() {
    switch (widget.jenisZakat) {
      case 'Zakat Penghasilan':
        return Icons.attach_money;
      case 'Zakat Emas':
        return Icons.scale;
      default:
        return Icons.calendar_today;
    }
  }
}