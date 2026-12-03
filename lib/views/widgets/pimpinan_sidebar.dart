import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../auth/login_view.dart';
import '../pimpinan/pimpinan_dashboard_view.dart';
import '../pimpinan/pimpinan_agenda_view.dart';
import '../pimpinan/pimpinan_guest_view.dart';
import '../pimpinan/pimpinan_disposition_view.dart';
import '../pimpinan/pimpinan_facility_view.dart';
import '../pimpinan/pimpinan_recap_view.dart';

class PimpinanSidebar extends StatelessWidget {
  final String leaderName;

  const PimpinanSidebar({super.key, required this.leaderName});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: AppConstants.primaryColor,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(Icons.admin_panel_settings_rounded, size: 40, color: Colors.white),
                const SizedBox(height: 10),
                const Text(
                  'PROKIMPA TOBA',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Text(
                  'Portal Eksekutif Pimpinan',
                  style: TextStyle(color: Colors.white70, fontSize: 10),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pejabat: $leaderName',
                  style: const TextStyle(color: Colors.white60, fontSize: 11),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard Utama'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => PimpinanDashboardView(leaderName: leaderName)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.event_note),
            title: const Text('Agenda Resmi Pimpinan'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => PimpinanAgendaView(leaderName: leaderName)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.book),
            title: const Text('Buku Tamu / Audiensi'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => PimpinanGuestView(leaderName: leaderName)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.mail),
            title: const Text('Disposisi Surat Masuk'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => PimpinanDispositionView(leaderName: leaderName)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.meeting_room),
            title: const Text('Fasilitas & Ruangan'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => PimpinanFacilityView(leaderName: leaderName)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.assessment),
            title: const Text('Rekapitulasi Laporan'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => PimpinanRecapView(leaderName: leaderName)),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Keluar (Logout)', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginView()),
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}