import 'package:flutter/material.dart';

/// Tampilan saat galeri belum memiliki foto.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.photo_camera_outlined,
              size: 72,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada foto dokumentasi',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Ketuk tombol + untuk mengambil foto dari kamera '
              'atau memilih foto dari galeri.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
