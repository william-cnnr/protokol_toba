import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../data/models/disposition_model.dart';

class DispositionDetailView extends StatelessWidget {
  final DispositionModel disposition;

  const DispositionDetailView({super.key, required this.disposition});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Surat Disposisi'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  disposition.subject,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppConstants.primaryColor),
                ),
                const Divider(height: 25),
                _buildInfoRow('Pengirim / Instansi', disposition.sender),
                const SizedBox(height: 12),
                _buildInfoRow('Tujuan Pimpinan', disposition.targetLeader),
                const SizedBox(height: 12),
                _buildInfoRow('Tanggal Diterima', disposition.dateReceived),
                const SizedBox(height: 12),
                _buildInfoRow('Catatan / Instruksi', disposition.note ?? '-'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 16)),
      ],
    );
  }
}