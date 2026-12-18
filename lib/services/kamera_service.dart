import 'package:image_picker/image_picker.dart';

/// Service akses kamera dan galeri perangkat.
///
/// Hasil tangkapan dikompresi dengan [maxWidth] dan [imageQuality]
/// agar berkas foto tidak terlalu besar. Method mengembalikan
/// path berkas foto, atau null apabila pengguna membatalkan.
class KameraService {
  final ImagePicker _picker = ImagePicker();
  static const double _lebarMaksimum = 1600;
  static const int _kualitasGambar = 85;

  /// Mengambil foto baru dari kamera perangkat.
  Future<String?> ambilDariKamera() async {
    final XFile? hasil = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: _lebarMaksimum,
      imageQuality: _kualitasGambar,
    );
    return hasil?.path;
  }

  /// Memilih foto yang sudah ada dari galeri perangkat.
  Future<String?> pilihDariGaleri() async {
    final XFile? hasil = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: _lebarMaksimum,
      imageQuality: _kualitasGambar,
    );
    return hasil?.path;
  }
}
