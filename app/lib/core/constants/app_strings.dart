/// UI string constants in Bahasa Indonesia used across SubWise.
///
/// Centralizing copy keeps screens clean and simplifies future localization.
abstract final class AppStrings {
  // -- App Info --
  static const String appName = 'SubWise';
  static const String appTagline = 'Tahu kemana uangmu pergi, setiap bulan.';

  // -- Navigation --
  static const String navHome = 'Home';
  static const String navSubscriptions = 'Langganan';
  static const String navCategories = 'Kategori';
  static const String navSettings = 'Pengaturan';

  // -- Dashboard --
  static const String monthlyExpense = 'Pengeluaran Bulan Ini';
  static const String yearlyEstimate = 'Estimasi tahunan';
  static const String upcomingBills = 'Segera Jatuh Tempo';
  static const String categoryBreakdown = 'Pengeluaran per Kategori';
  static const String perMonth = '/bln';

  // -- Subscription --
  static const String addSubscription = 'Tambah Langganan';
  static const String editSubscription = 'Edit Langganan';
  static const String mySubscriptions = 'Langganan Saya';
  static const String serviceName = 'Nama Layanan';
  static const String price = 'Harga';
  static const String currency = 'Mata Uang';
  static const String billingCycle = 'Siklus Pembayaran';
  static const String billingDate = 'Tanggal Jatuh Tempo';
  static const String startDate = 'Tanggal Mulai';
  static const String category = 'Kategori';
  static const String reminder = 'Pengingat';
  static const String notes = 'Catatan';
  static const String save = 'Simpan';
  static const String inactiveBadge = 'Nonaktif';

  // -- Billing Cycles --
  static const String weekly = 'Mingguan';
  static const String monthly = 'Bulanan';
  static const String yearly = 'Tahunan';

  // -- Empty States --
  static const String emptyTitle = 'Belum ada langganan tercatat.';
  static const String emptySubtitle =
      'Catat langganan streaming, rumah tangga, atau tools kerjamu untuk '
      'melihat ringkasan pengeluaran di sini.';

  // -- Dialogs --
  static const String deleteTitle = 'Hapus Langganan?';
  static const String deleteConfirm =
      'akan dihapus dari daftar. Tindakan ini tidak bisa dibatalkan.';
  static const String cancel = 'Batal';
  static const String delete = 'Hapus';

  // -- Search --
  static const String searchHint = 'Cari langganan...';
  static const String notFound = 'Tidak ditemukan';
  static const String tryOtherKeyword = 'Coba kata kunci lain.';

  // -- Settings --
  static const String primaryCurrency = 'Mata Uang Utama';
  static const String theme = 'Tema';
  static const String themeLight = 'Terang';
  static const String themeDark = 'Gelap';
  static const String themeSystem = 'Ikuti Sistem';
  static const String notificationSettings = 'Pengingat Jatuh Tempo';
  static const String exportData = 'Export Data (CSV)';
  static const String deleteAllData = 'Hapus Semua Data';
  static const String appVersion = 'Versi Aplikasi';
  static const String privacyPolicy = 'Kebijakan Privasi';

  // -- Validation --
  static const String requiredField = 'Wajib diisi';
  static const String invalidPrice = 'Harga harus angka positif';

  // -- Snackbar --
  static const String savedSuccess = 'Berhasil disimpan!';
  static const String deletedSuccess = 'Berhasil dihapus.';
}
