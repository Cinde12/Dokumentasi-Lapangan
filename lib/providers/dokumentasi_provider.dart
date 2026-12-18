import 'package:flutter/foundation.dart';

import '../models/foto_dokumentasi.dart';
import '../services/kamera_service.dart';

/// State galeri foto dokumentasi.
///
/// Menyimpan daftar [FotoDokumentasi] dan memberi tahu UI melalui
/// [notifyListeners] setiap ada foto ditambah atau dihapus.
class DokumentasiProvider extends ChangeNotifier {
  DokumentasiProvider({KameraService? kameraService})
    : _kameraService = kameraService ?? KameraService();
  final KameraService _kameraService;
  final List<FotoDokumentasi> _daftarFoto = [];
  bool _sedangMemuat = false;
  List<FotoDokumentasi> get daftarFoto => List.unmodifiable(_daftarFoto);
  bool get sedangMemuat => _sedangMemuat;
  bool get kosong => _daftarFoto.isEmpty;

  /// Mengambil foto dari kamera lalu menambahkannya ke galeri.
  /// Mengembalikan true apabila foto berhasil ditambahkan.
  Future<bool> tambahDariKamera() async {
    return _tambahFoto(_kameraService.ambilDariKamera);
  }

  /// Memilih foto dari galeri lalu menambahkannya ke galeri.
  /// Mengembalikan true apabila foto berhasil ditambahkan.
  Future<bool> tambahDariGaleri() async {
    return _tambahFoto(_kameraService.pilihDariGaleri);
  }

  Future<bool> _tambahFoto(Future<String?> Function() ambilFoto) async {
    _sedangMemuat = true;
    notifyListeners();
    try {
      final pathFoto = await ambilFoto();
      if (pathFoto == null) return false; // pengguna membatalkan
      _daftarFoto.insert(0, FotoDokumentasi.dariPath(pathFoto));
      return true;
    } finally {
      _sedangMemuat = false;
      notifyListeners();
    }
  }

  /// Menghapus foto dengan [id] tertentu dari galeri.
  void hapusFoto(String id) {
    _daftarFoto.removeWhere((foto) => foto.id == id);
    notifyListeners();
  }

  /// Mengganti judul foto dengan [id] tertentu.
  void ubahJudul(String id, String judulBaru) {
    final indeks = _daftarFoto.indexWhere((foto) => foto.id == id);
    if (indeks == -1) return;
    _daftarFoto[indeks] = _daftarFoto[indeks].copyWith(judul: judulBaru);
    notifyListeners();
  }
}
