import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/foto_dokumentasi.dart';
import '../providers/dokumentasi_provider.dart';
import '../utils/izin_perangkat.dart';
import '../widgets/empty_state.dart';
import '../widgets/foto_card.dart';
import 'detail_foto_screen.dart';
import 'kamera_preview_screen.dart';

/// Pilihan pengurutan galeri (Latihan 3).
enum UrutanFoto { terbaru, terlama, judulAZ, judulZA }

/// Layar utama: galeri foto dokumentasi lapangan.
class GaleriScreen extends StatefulWidget {
  const GaleriScreen({super.key});

  @override
  State<GaleriScreen> createState() => _GaleriScreenState();
}

class _GaleriScreenState extends State<GaleriScreen> {
  // State lokal Latihan 2: Seleksi banyak foto
  final Set<String> _idTerpilih = {};
  bool get _modeSeleksi => _idTerpilih.isNotEmpty;

  // State lokal Latihan 3: Pencarian & pengurutan
  final TextEditingController _cariController = TextEditingController();
  String _kataKunci = '';
  UrutanFoto _urutan = UrutanFoto.terbaru;

  @override
  void dispose() {
    _cariController.dispose();
    super.dispose();
  }

  /// Menyaring dan mengurutkan salinan daftar foto (Latihan 3).
  List<FotoDokumentasi> _filterDanUrutkan(List<FotoDokumentasi> daftarAsli) {
    final kata = _kataKunci.trim().toLowerCase();
    final hasil = daftarAsli.where((foto) {
      if (kata.isEmpty) return true;
      return foto.judul.toLowerCase().contains(kata);
    }).toList();

    hasil.sort((a, b) {
      switch (_urutan) {
        case UrutanFoto.terbaru:
          return b.waktuAmbil.compareTo(a.waktuAmbil);
        case UrutanFoto.terlama:
          return a.waktuAmbil.compareTo(b.waktuAmbil);
        case UrutanFoto.judulAZ:
          return a.judul.toLowerCase().compareTo(b.judul.toLowerCase());
        case UrutanFoto.judulZA:
          return b.judul.toLowerCase().compareTo(a.judul.toLowerCase());
      }
    });

    return hasil;
  }

  void _alihSeleksi(String id) {
    setState(() {
      if (_idTerpilih.contains(id)) {
        _idTerpilih.remove(id);
      } else {
        _idTerpilih.add(id);
      }
    });
  }

  void _batalSeleksi() {
    setState(() => _idTerpilih.clear());
  }

  @override
  Widget build(BuildContext context) {
    final sedangMemuat = context.watch<DokumentasiProvider>().sedangMemuat;

    return Scaffold(
      appBar: _modeSeleksi ? _appBarSeleksi(context) : _appBarNormal(),
      body: Consumer<DokumentasiProvider>(
        builder: (context, provider, child) {
          if (provider.kosong) return const EmptyState();

          final daftarTampil = _filterDanUrutkan(provider.daftarFoto);

          return Column(
            children: [
              // Bilah pencarian real-time (Latihan 3)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextField(
                  controller: _cariController,
                  onChanged: (nilai) => setState(() => _kataKunci = nilai),
                  decoration: InputDecoration(
                    hintText: 'Cari judul foto...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _kataKunci.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _cariController.clear();
                              setState(() => _kataKunci = '');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    isDense: true,
                  ),
                ),
              ),
              Expanded(
                child: daftarTampil.isEmpty
                    ? const Center(
                        child: Text('Tidak ada foto yang sesuai pencarian.'),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.85,
                            ),
                        itemCount: daftarTampil.length,
                        itemBuilder: (context, indeks) {
                          final foto = daftarTampil[indeks];
                          return _itemGaleri(context, provider, foto);
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: _modeSeleksi
          ? null
          : FloatingActionButton(
              onPressed: sedangMemuat
                  ? null
                  : () => _tampilkanPilihanSumber(context),
              tooltip: 'Tambah foto',
              child: sedangMemuat
                  ? const CircularProgressIndicator()
                  : const Icon(Icons.add_a_photo),
            ),
    );
  }

  AppBar _appBarNormal() {
    return AppBar(
      title: const Text('Dokumentasi Lapangan'),
      backgroundColor: Colors.deepPurple,
      foregroundColor: Colors.white,
      actions: [
        // Dropdown pengurutan (Latihan 3)
        PopupMenuButton<UrutanFoto>(
          tooltip: 'Urutkan foto',
          icon: const Icon(Icons.sort),
          initialValue: _urutan,
          onSelected: (pilihan) => setState(() => _urutan = pilihan),
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: UrutanFoto.terbaru,
              child: Text('Waktu: Terbaru'),
            ),
            PopupMenuItem(
              value: UrutanFoto.terlama,
              child: Text('Waktu: Terlama'),
            ),
            PopupMenuItem(
              value: UrutanFoto.judulAZ,
              child: Text('Judul: A - Z'),
            ),
            PopupMenuItem(
              value: UrutanFoto.judulZA,
              child: Text('Judul: Z - A'),
            ),
          ],
        ),
      ],
    );
  }

  /// AppBar khusus saat mode seleksi banyak foto aktif (Latihan 2).
  AppBar _appBarSeleksi(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.deepPurple.shade800,
      foregroundColor: Colors.white,
      leading: IconButton(
        icon: const Icon(Icons.close),
        onPressed: _batalSeleksi,
      ),
      title: Text('${_idTerpilih.length} dipilih'),
      actions: [
        IconButton(
          tooltip: 'Hapus foto terpilih',
          icon: const Icon(Icons.delete),
          onPressed: () async {
            final yakin = await _konfirmasiHapusBanyak(
              context,
              _idTerpilih.length,
            );
            if (!yakin || !context.mounted) return;

            context.read<DokumentasiProvider>().hapusBanyak(_idTerpilih);
            final jumlah = _idTerpilih.length;
            setState(() => _idTerpilih.clear());

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('$jumlah foto berhasil dihapus')),
            );
          },
        ),
      ],
    );
  }

  Widget _itemGaleri(
    BuildContext context,
    DokumentasiProvider provider,
    FotoDokumentasi foto,
  ) {
    final terpilih = _idTerpilih.contains(foto.id);

    final card = FotoCard(
      foto: foto,
      modeSeleksi: _modeSeleksi,
      terpilih: terpilih,
      onTap: () {
        if (_modeSeleksi) {
          _alihSeleksi(foto.id);
        } else {
          _bukaDetail(context, foto);
        }
      },
      onLongPress: () {
        if (_modeSeleksi) {
          _alihSeleksi(foto.id);
        } else {
          _tampilkanOpsi(context, provider, foto);
        }
      },
    );

    if (_modeSeleksi) return card;

    return Dismissible(
      key: ValueKey(foto.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) => _konfirmasiHapus(context, foto),
      onDismissed: (_) {
        provider.hapusFoto(foto.id);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Foto "${foto.judul}" dihapus')));
      },
      child: card,
    );
  }

  void _bukaDetail(BuildContext context, FotoDokumentasi foto) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetailFotoScreen(foto: foto, pathFoto: foto.pathFoto),
      ),
    );
  }

  Future<bool> _konfirmasiHapus(
    BuildContext context,
    FotoDokumentasi foto,
  ) async {
    final hasil = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Foto'),
        content: Text('Hapus foto "${foto.judul}" dari galeri?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    return hasil ?? false;
  }

  Future<bool> _konfirmasiHapusBanyak(BuildContext context, int jumlah) async {
    final hasil = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Banyak Foto'),
        content: Text('Hapus $jumlah foto terpilih dari galeri?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    return hasil ?? false;
  }

  /// (Latihan 1) Dialog untuk mengubah judul foto dengan validasi tidak kosong.
  Future<void> _dialogUbahJudul(
    BuildContext context,
    FotoDokumentasi foto,
  ) async {
    final controller = TextEditingController(text: foto.judul);
    String? pesanError;

    final judulBaru = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: const Text('Ubah Judul Foto'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Judul baru',
              errorText: pesanError,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                final teks = controller.text.trim();
                if (teks.isEmpty) {
                  setStateDialog(() => pesanError = 'Judul tidak boleh kosong');
                  return;
                }
                Navigator.of(dialogContext).pop(teks);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    controller.dispose();

    if (judulBaru != null && context.mounted) {
      context.read<DokumentasiProvider>().ubahJudul(foto.id, judulBaru);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul foto berhasil diperbarui')),
      );
    }
  }

  void _tampilkanOpsi(
    BuildContext context,
    DokumentasiProvider provider,
    FotoDokumentasi foto,
  ) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.visibility),
              title: const Text('Lihat Detail'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _bukaDetail(context, foto);
              },
            ),
            // Opsi Latihan 1
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Ubah Judul'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _dialogUbahJudul(context, foto);
              },
            ),
            // Opsi Latihan 2
            ListTile(
              leading: const Icon(Icons.check_box_outlined),
              title: const Text('Pilih Foto (Seleksi Banyak)'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _alihSeleksi(foto.id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text('Hapus Foto'),
              onTap: () async {
                Navigator.of(sheetContext).pop();
                final yakin = await _konfirmasiHapus(context, foto);
                if (yakin) provider.hapusFoto(foto.id);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _tampilkanPilihanSumber(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Ambil dari Kamera'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _tambahFoto(context, dariKamera: true);
              },
            ),
            // Opsi Latihan 4: Live Camera Preview
            ListTile(
              leading: const Icon(Icons.camera),
              title: const Text('Kamera Langsung (Live Preview)'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const KameraPreviewScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _tambahFoto(context, dariKamera: false);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _tambahFoto(
    BuildContext context, {
    required bool dariKamera,
  }) async {
    final status = dariKamera ? await mintaIzinKamera() : StatusIzin.diizinkan;

    if (!context.mounted) return;

    if (status == StatusIzin.ditolak) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Izin ditolak. Aktifkan izin untuk melanjutkan.'),
        ),
      );
      return;
    }

    if (status == StatusIzin.ditolakPermanen) {
      await _tampilkanDialogPengaturan(context);
      return;
    }

    final provider = context.read<DokumentasiProvider>();
    if (dariKamera) {
      await provider.tambahDariKamera();
    } else {
      await provider.tambahDariGaleri();
    }
  }

  Future<void> _tampilkanDialogPengaturan(BuildContext context) async {
    final buka = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Izin Diperlukan'),
        content: const Text(
          'Izin kamera/galeri ditolak permanen. '
          'Aktifkan izin melalui Pengaturan aplikasi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Nanti'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Buka Pengaturan'),
          ),
        ],
      ),
    );

    if (buka ?? false) await bukaPengaturanAplikasi();
  }
}
