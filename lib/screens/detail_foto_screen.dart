import 'dart:io';

import 'package:flutter/material.dart';

import '../models/foto_dokumentasi.dart';

/// Layar detail satu foto dokumentasi (dilengkapi Watermark Overlay - Latihan 5).
class DetailFotoScreen extends StatefulWidget {
  const DetailFotoScreen({
    super.key,
    required this.foto,
    required this.pathFoto,
  });

  final FotoDokumentasi foto;
  final String pathFoto;

  @override
  State<DetailFotoScreen> createState() => _DetailFotoScreenState();
}

class _DetailFotoScreenState extends State<DetailFotoScreen> {
  final TransformationController _controller = TransformationController();
  bool _sudahDiperbesar = false;
  bool _tampilkanWatermark = true; // State untuk Latihan 5

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _alihZoom() {
    setState(() {
      _sudahDiperbesar = !_sudahDiperbesar;
      _controller.value = _sudahDiperbesar
          ? Matrix4.identity().scaled(2.5)
          : Matrix4.identity();
    });
  }

  String _formatWaktu(DateTime waktu) {
    String dua(int nilai) => nilai.toString().padLeft(2, '0');
    return '${dua(waktu.day)}-${dua(waktu.month)}-${waktu.year} '
        '${dua(waktu.hour)}:${dua(waktu.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final foto = widget.foto;
    final pathFoto = widget.pathFoto;

    return Scaffold(
      appBar: AppBar(
        title: Text(foto.judul),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          // Tombol tampilkan/sembunyikan watermark (Latihan 5)
          IconButton(
            tooltip: _tampilkanWatermark
                ? 'Sembunyikan watermark'
                : 'Tampilkan watermark',
            icon: Icon(
              _tampilkanWatermark ? Icons.visibility : Icons.visibility_off,
            ),
            onPressed: () {
              setState(() => _tampilkanWatermark = !_tampilkanWatermark);
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  onDoubleTap: _alihZoom,
                  child: InteractiveViewer(
                    transformationController: _controller,
                    minScale: 1,
                    maxScale: 4,
                    child: Image.file(
                      File(pathFoto),
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(Icons.broken_image, size: 64),
                        );
                      },
                    ),
                  ),
                ),
                // Overlay Watermark (Latihan 5)
                if (_tampilkanWatermark)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      color: Colors.black54,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            foto.judul,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatWaktu(foto.waktuAmbil),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  foto.judul,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text('Diambil pada ${_formatWaktu(foto.waktuAmbil)}'),
                const SizedBox(height: 4),
                const Text(
                  'Cubit (pinch) atau ketuk dua kali untuk memperbesar foto.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
