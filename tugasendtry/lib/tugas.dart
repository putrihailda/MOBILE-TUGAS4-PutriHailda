import 'package:flutter/material.dart';

class Dosen {
  String nip;
  String nama;
  Dosen(this.nip, this.nama);
}

class Mahasiswa {
  String nim;
  String nama;
  String prodi;
  String kelas;
  int angkatan;
  Dosen pa;

  Mahasiswa(
    this.nim,
    this.nama,
    this.prodi,
    this.kelas,
    this.angkatan,
    this.pa,
  );
}

// --- Main Application Setup (Tinggal copy dari kode sebelumnya) ---
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Data Mahasiswa & Dosen',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const TugasPage(),
    );
  }
}
// -------------------

class TugasPage extends StatefulWidget {
  const TugasPage({super.key});

  @override
  State<TugasPage> createState() => _TugasPageState();
}

class _TugasPageState extends State<TugasPage> {
  // DATA GLOBAL
  List<Dosen> daftarDosen = [];
  List<Mahasiswa> daftarMahasiswa = [];

  // CONTROLLER DOSEN
  final nipController = TextEditingController();
  final namaDosenController = TextEditingController();

  // CONTROLLER MAHASISWA
  final nimController = TextEditingController();
  final namaMhsController = TextEditingController();
  final prodiController = TextEditingController();
  final kelasController = TextEditingController();
  final angkatanController = TextEditingController();

  // --- PENAMBAHAN BARU: CONTROLLER PENCARIAN ---
  final searchController = TextEditingController();

  Dosen? selectedDosen; // PA

  // --- PENAMBAHAN BARU: LOGIKA FILTER/PENCARIAN ---
  List<Mahasiswa> get filteredMahasiswa {
    final keyword = searchController.text.toLowerCase();
    
    // Jika kolom search kosong, kembalikan semua data
    if (keyword.isEmpty) {
      return daftarMahasiswa;
    }

    // Filter data berdasarkan keyword yang cocok di nama atau NIM
    return daftarMahasiswa.where((mhs) {
      final nama = mhs.nama.toLowerCase();
      final nim = mhs.nim.toLowerCase();
      return nama.contains(keyword) || nim.contains(keyword);
    }).toList();
  }
  // ----------------------------------------------

  void tambahDosen() {
    if (nipController.text.isEmpty || namaDosenController.text.isEmpty) return;
    setState(() {
      daftarDosen.add(Dosen(nipController.text, namaDosenController.text));
      nipController.clear();
      namaDosenController.clear();
    });
  }

  void tambahMahasiswa() {
    if (nimController.text.isEmpty ||
        namaMhsController.text.isEmpty ||
        prodiController.text.isEmpty ||
        kelasController.text.isEmpty ||
        angkatanController.text.isEmpty ||
        selectedDosen == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pastikan semua field terisi dan Dosen PA terpilih.')),
      );
      return;
    }

    final angkatanInt = int.tryParse(angkatanController.text);
    if (angkatanInt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Angkatan harus berupa angka.')),
      );
      return;
    }

    setState(() {
      daftarMahasiswa.add(
        Mahasiswa(
          nimController.text,
          namaMhsController.text,
          prodiController.text,
          kelasController.text,
          angkatanInt,
          selectedDosen!,
        ),
      );
      nimController.clear();
      namaMhsController.clear();
      prodiController.clear();
      kelasController.clear();
      angkatanController.clear();
      selectedDosen = null;
    });
  }

  @override
  void dispose() {
    // Membebaskan sumber daya controller
    nipController.dispose();
    namaDosenController.dispose();
    nimController.dispose();
    namaMhsController.dispose();
    prodiController.dispose();
    kelasController.dispose();
    angkatanController.dispose();
    searchController.dispose(); // Jangan lupa dispose controller baru
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Data Mahasiswa & Dosen")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ... (Bagian Input Dosen dan Mahasiswa) ...
            const Text(
              "Input Dosen",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextField(
              controller: nipController,
              decoration: const InputDecoration(labelText: "NIP Dosen"),
            ),
            TextField(
              controller: namaDosenController,
              decoration: const InputDecoration(labelText: "Nama Dosen"),
            ),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: tambahDosen, child: const Text("Tambah Dosen")),
            const Divider(),

            const Text(
              "Input Mahasiswa",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextField(
              controller: nimController,
              decoration: const InputDecoration(labelText: "NIM"),
            ),
            TextField(
              controller: namaMhsController,
              decoration: const InputDecoration(labelText: "Nama"),
            ),
            TextField(
              controller: prodiController,
              decoration: const InputDecoration(labelText: "Prodi"),
            ),
            TextField(
              controller: kelasController,
              decoration: const InputDecoration(labelText: "Kelas"),
            ),
            TextField(
              controller: angkatanController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Angkatan"),
            ),

            DropdownButton<Dosen>(
              hint: const Text("Pilih Dosen PA"),
              isExpanded: true,
              value: selectedDosen,
              items: daftarDosen.map((d) {
                return DropdownMenuItem<Dosen>(
                  value: d,
                  child: Text("${d.nama} (${d.nip})"),
                );
              }).toList(),
              onChanged: (Dosen? dosen) {
                setState(() {
                  selectedDosen = dosen;
                });
              },
            ),

            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: daftarDosen.isNotEmpty ? tambahMahasiswa : null,
              child: const Text("Tambah Mahasiswa"),
            ),
            const Divider(),

            // --- PENAMBAHAN BARU: INPUT PENCARIAN ---
            const Text(
              "Daftar Mahasiswa",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextField(
              controller: searchController,
              decoration: const InputDecoration(
                labelText: "Cari Mahasiswa (Nama / NIM)",
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                // Panggil setState setiap kali teks berubah untuk memperbarui daftar
                setState(() {});
              },
            ),
            const SizedBox(height: 10),
            // --------------------------------------

            // Perubahan: Menggunakan filteredMahasiswa
            if (filteredMahasiswa.isEmpty && searchController.text.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 10.0),
                child: Text("Belum ada data Mahasiswa."),
              )
            else if (filteredMahasiswa.isEmpty && searchController.text.isNotEmpty)
               const Padding(
                padding: EdgeInsets.only(top: 10.0),
                child: Text("Data mahasiswa tidak ditemukan."),
              ),
              
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredMahasiswa.length,
              itemBuilder: (context, index) {
                final m = filteredMahasiswa[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    title: Text("${m.nama} (${m.nim})"),
                    subtitle: Text(
                      "Prodi: ${m.prodi}, Kelas: ${m.kelas}, Angkatan: ${m.angkatan}\nPA: ${m.pa.nama} (${m.pa.nip})",
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}