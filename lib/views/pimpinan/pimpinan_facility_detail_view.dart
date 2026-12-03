import 'package:flutter/material.dart';
import '../../core/constants.dart';

class PimpinanFacilityDetailView extends StatelessWidget {
  final Map<String, dynamic> facility;

  const PimpinanFacilityDetailView({super.key, required this.facility});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Fasilitas Pimpinan'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Informasi Sarana & Prasarana',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppConstants.primaryColor),
                ),
                const Divider(height: 24),
                _buildDetailRow('Nama Fasilitas:', facility['name'] ?? 'Ruang Rapat Utama'),
                _buildDetailRow('Kategori:', facility['category'] ?? 'Ruangan Protokol'),
                _buildDetailRow('Kapasitas:', facility['capacity'] ?? '50 Orang'),
                _buildDetailRow('Status:', facility['status'] ?? 'Tersedia'),
                const SizedBox(height: 12),
                const Text('Keterangan / Fasilitas Pendukung:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                const SizedBox(height: 4),
                Text(facility['description'] ?? 'Dilengkapi proyektor, sound system, dan AC sentral.', style: const TextStyle(fontSize: 15)),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('KEMBALI'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 130, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black54))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}