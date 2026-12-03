class LeaderConstants {
  // Daftar resmi jabatan pimpinan di aplikasi Prokimpa Toba
  static const List<String> list = [
    'BUPATI',
    'WAKIL BUPATI',
    'SEKDA',
    'KETUA DPRD',
  ];

  // Helper untuk normalisasi teks pencocokan
  static bool match(String? target, String? current) {
    if (target == null || current == null) return false;
    return target.trim().toUpperCase() == current.trim().toUpperCase();
  }
}