import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../data/models/disposition_model.dart';

class PimpinanDispositionDetailView extends StatelessWidget {
  final DispositionModel disposition;

  const PimpinanDispositionDetailView({super.key, required this.disposition});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Disposisi Surat'),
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
                  'Informasi Surat Masuk & Disposisi',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppConstants.primaryColor),
                ),
                const Divider(height: 24),
                _buildDetailRow('Pengirim / Instansi:', disposition.sender),
                _buildDetailRow('Perihal Surat:', disposition.subject),
                _buildDetailRow('Tujuan Pimpinan:', disposition.targetLeader),
                _buildDetailRow('Tanggal Diterima:', disposition.dateReceived),
                const SizedBox(height: 12),
                const Text('Catatan / Instruksi Disposisi:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                const SizedBox(height: 4),
                Text(disposition.note ?? 'Tidak ada catatan khusus.', style: const TextStyle(fontSize: 15)),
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