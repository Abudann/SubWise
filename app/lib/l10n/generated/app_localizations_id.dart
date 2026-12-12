// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appName => 'SubWise';

  @override
  String get appTagline => 'Tahu kemana uangmu pergi, setiap bulan.';

  @override
  String get splashTagline => 'Kendali Langganan Pribadi';

  @override
  String get navHome => 'Home';

  @override
  String get navSubscriptions => 'Langganan';

  @override
  String get navCategories => 'Kategori';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get onboardingSkip => 'Lewati';

  @override
  String get onboardingNext => 'Lanjut';

  @override
  String get onboardingStart => 'Mulai Sekarang';

  @override
  String get onboardingLanguageLabel => 'BAHASA · LANGUAGE';

  @override
  String get onboardingCurrencyLabel => 'MATA UANG UTAMA';

  @override
  String get onboardingSlide1Title => 'Buku Kas Langganan Pribadi';

  @override
  String get onboardingSlide1Body => 'Catat semua pengeluaran berulang di satu tempat, 100% offline dan privat.';

  @override
  String get onboardingSlide2Title => 'Visualisasi Transparan';

  @override
  String get onboardingSlide2Body => 'Pantau alokasi biaya per kategori dengan gelombang progres yang tenang bebas distraksi.';

  @override
  String get onboardingSlide3Title => 'Pengingat Tepat Waktu';

  @override
  String get onboardingSlide3Body => 'Hindari tagihan mengejutkan dengan pengingat jatuh tempo lokal dan pilih mata uang utamamu.';

  @override
  String get onboardingLedgerHeader => 'Buku Kas Lokal';

  @override
  String get onboardingLedgerSubheader => 'Tanpa akun, tanpa pelacakan';

  @override
  String get onboardingLedgerBadge => 'OFFLINE';

  @override
  String get onboardingLedgerFooter => 'Seluruh catatan tersimpan aman di perangkat Anda';

  @override
  String get onboardingSampleSpotifyMeta => 'Bulanan · Streaming';

  @override
  String get onboardingSampleNetflixMeta => 'Bulanan · Streaming';

  @override
  String get onboardingSampleGithubMeta => 'Bulanan · USD 10';

  @override
  String get onboardingSampleSpotifyAmount => 'Rp 86.900';

  @override
  String get onboardingSampleNetflixAmount => 'Rp 120.000';

  @override
  String get onboardingSampleGithubAmount => 'Rp 162.500';

  @override
  String get onboardingBreakdownTitle => 'Alokasi Kategori';

  @override
  String get onboardingBreakdownPeriod => 'Bulanan';

  @override
  String get onboardingBreakdownStreamingSub => '3 layanan · 46% total';

  @override
  String get onboardingBreakdownStreamingAmount => 'Rp 356rb';

  @override
  String get onboardingBreakdownProductivitySub => '2 layanan · 34% total';

  @override
  String get onboardingBreakdownProductivityAmount => 'Rp 288rb';

  @override
  String get onboardingBreakdownTotalLabel => 'Total Alokasi Bulanan';

  @override
  String get onboardingBreakdownTotalAmount => 'Rp 847.500';

  @override
  String get onboardingReminderHeader => 'Pengingat Lokal Aktif';

  @override
  String get onboardingReminderSubheader => 'Notifikasi sebelum debit otomatis';

  @override
  String get onboardingSampleDue1Sub => 'Streaming · 25 Nov';

  @override
  String get onboardingSampleDue1Amount => 'Rp 120.000';

  @override
  String get onboardingSampleDue2Sub => 'Produktivitas · 27 Nov';

  @override
  String get onboardingSampleDue2Amount => 'Rp 185.000';

  @override
  String get themeLightTooltip => 'Mode Terang';

  @override
  String get themeDarkTooltip => 'Mode Gelap';

  @override
  String get dashboardQuickSchedule => 'Jadwal';

  @override
  String get dashboardQuickScheduleSemantic => 'Jadwal Tagihan Bulanan';

  @override
  String get dashboardQuickSavings => 'Hemat';

  @override
  String get dashboardQuickSavingsSemantic => 'Simulasi Hemat Langganan';

  @override
  String get dashboardQuickReminders => 'Pengingat';

  @override
  String get dashboardQuickRemindersSemantic => 'Atur Pengingat Tagihan';

  @override
  String get dashboardQuickExport => 'Ekspor';

  @override
  String get dashboardQuickExportSemantic => 'Ekspor Data CSV';

  @override
  String get dashboardEmptyTitle => 'Buku Kas Masih Kosong';

  @override
  String get dashboardEmptyBody => 'Catat langganan rutin seperti streaming, cloud, atau utilitas agar total pengeluaran bulanan dan jadwal jatuh tempo terpantau tenang di satu tempat.';

  @override
  String get dashboardErrorTitle => 'Gagal Memuat Ringkasan';

  @override
  String get dashboardErrorBody => 'Terjadi kendala saat membaca data lokal. Silakan coba lagi.';

  @override
  String get tryAgain => 'Coba Lagi';

  @override
  String get heroMonthlyTitle => 'Pengeluaran Bulan Ini';

  @override
  String get heroYearlyTitle => 'Estimasi Tahunan';

  @override
  String heroActiveSubscriptions(int count) {
    return '$count langganan aktif';
  }

  @override
  String heroAvgPerMonth(String amount) {
    return 'Rata-rata $amount/bulan';
  }

  @override
  String heroEstPerYear(String amount) {
    return 'Estimasi $amount/tahun';
  }

  @override
  String heroCycleDay(int day, int total) {
    return 'Hari $day/$total';
  }

  @override
  String heroCycleSemantic(String cycleLabel) {
    return 'Progres siklus bulan berjalan $cycleLabel';
  }

  @override
  String get heroPartialRatesUnavailable => 'Sebagian kurs belum tersedia';

  @override
  String get heroOfflineRates => 'Kurs offline';

  @override
  String heroNextBill(String name, String relative) {
    return 'Berikutnya: $name · $relative';
  }

  @override
  String get heroNoUpcoming => 'Belum ada jadwal tagihan mendatang';

  @override
  String get heroToggleMonth => 'Bln';

  @override
  String get heroToggleYear => 'Thn';

  @override
  String get heroToggleMonthSemantic => 'Tampilkan pengeluaran bulanan';

  @override
  String get heroToggleYearSemantic => 'Tampilkan estimasi tahunan';

  @override
  String get upcomingBillsTitle => 'Segera Jatuh Tempo';

  @override
  String get seeAll => 'Lihat semua';

  @override
  String get upcomingBillsEmpty => 'Belum ada jadwal tagihan mendatang.';

  @override
  String get categoryAllocationTitle => 'Alokasi Kategori';

  @override
  String get manage => 'Atur';

  @override
  String get donutTapToReset => 'Ketuk lagi untuk kembali ke keseluruhan';

  @override
  String get donutTapToFocus => 'Ketuk potongan atau kategori untuk fokus';

  @override
  String donutCategoryCount(int count) {
    return '$count kategori';
  }

  @override
  String donutServiceCount(int count) {
    return '$count layanan';
  }

  @override
  String get categoryFallbackLabel => 'Kategori';

  @override
  String get calendarTitle => 'Jadwal Tagihan';

  @override
  String get calendarPrevMonth => 'Bulan sebelumnya';

  @override
  String get calendarNextMonth => 'Bulan berikutnya';

  @override
  String get calendarWeekdayMon => 'Sen';

  @override
  String get calendarWeekdayTue => 'Sel';

  @override
  String get calendarWeekdayWed => 'Rab';

  @override
  String get calendarWeekdayThu => 'Kam';

  @override
  String get calendarWeekdayFri => 'Jum';

  @override
  String get calendarWeekdaySat => 'Sab';

  @override
  String get calendarWeekdaySun => 'Min';

  @override
  String calendarDaySemanticBills(int day, int count) {
    return 'Tanggal $day, $count tagihan';
  }

  @override
  String calendarDaySemantic(int day) {
    return 'Tanggal $day';
  }

  @override
  String calendarSelectedDate(int day, String shortMonth) {
    return 'Tanggal $day $shortMonth';
  }

  @override
  String calendarMonthTotal(String monthLabel) {
    return 'Total $monthLabel';
  }

  @override
  String get calendarAll => 'Semua';

  @override
  String calendarBillCount(int count) {
    return '$count tagihan';
  }

  @override
  String calendarEmptyDay(int day, String shortMonth) {
    return 'Tidak ada tagihan jatuh tempo di tanggal $day $shortMonth.';
  }

  @override
  String get calendarEmptyMonth => 'Tidak ada tagihan aktif di bulan ini.';

  @override
  String get savingsTitle => 'Simulasi Hemat';

  @override
  String get savingsSubtitle => 'Centang layanan yang ingin dievaluasi untuk melihat potensi hemat per bulan & tahun.';

  @override
  String get savingsPotentialMonthly => 'Potensi Hemat / Bulan';

  @override
  String savingsPercentSaved(int percent) {
    return '$percent% lebih hemat';
  }

  @override
  String savingsYearlyAndSelected(String amount, int count) {
    return 'Setara $amount/tahun · $count dipilih';
  }

  @override
  String get savingsEmpty => 'Belum ada langganan aktif untuk disimulasikan.';

  @override
  String get savingsReset => 'Reset';

  @override
  String get savingsSelectPrompt => 'Pilih untuk Simulasi';

  @override
  String savingsPauseAction(int count) {
    return 'Jeda $count Langganan';
  }

  @override
  String savingsPausedSnackBar(int count, String amount) {
    return '$count langganan dijeda · Hemat $amount/bln';
  }

  @override
  String get perMonthShort => '/bln';

  @override
  String get remindersTitle => 'Pengingat Tagihan';

  @override
  String remindersActiveSummary(int enabled, int total) {
    return '$enabled dari $total langganan aktif diingatkan';
  }

  @override
  String get remindersDefaultLabel => 'Default Pengingat Langganan Baru';

  @override
  String get remindersStatusSection => 'Status Pengingat Aktif';

  @override
  String get remindersEmpty => 'Belum ada langganan aktif.';

  @override
  String remindersDueMeta(String lead, String date) {
    return '$lead · Jatuh tempo $date';
  }

  @override
  String get remindersOff => 'Pengingat nonaktif';

  @override
  String get exportTitle => 'Ekspor Data (CSV)';

  @override
  String exportSubtitle(int count, String fileName) {
    return '$count langganan · $fileName';
  }

  @override
  String get exportEmpty => 'Belum ada data langganan untuk diekspor.';

  @override
  String get exportShareTitle => 'Bagikan File CSV';

  @override
  String get exportShareSubtitle => 'Kirim ke WhatsApp, Gmail, Drive, atau aplikasi lain';

  @override
  String get exportSaveTitle => 'Simpan ke Perangkat';

  @override
  String get exportSaveSubtitle => 'Simpan ke folder Download/SubWise atau pilih folder .csv';

  @override
  String get exportCopyTitle => 'Salin Teks CSV';

  @override
  String get exportCopySubtitle => 'Salin ke clipboard untuk ditempel ke Excel / Sheets';

  @override
  String exportSavedSnackBar(String path) {
    return 'CSV tersimpan di $path';
  }

  @override
  String get exportShareError => 'Gagal membagikan file CSV. Coba opsi Simpan atau Salin.';

  @override
  String get exportSaveError => 'Gagal menyimpan file CSV ke perangkat.';

  @override
  String exportCopiedSnackBar(int count) {
    return 'Data CSV ($count langganan) disalin ke clipboard.';
  }

  @override
  String get mySubscriptions => 'Langganan Saya';

  @override
  String get addSubscription => 'Tambah Langganan';

  @override
  String get editSubscription => 'Edit Langganan';

  @override
  String get searchHint => 'Cari langganan...';

  @override
  String get clearSearchTooltip => 'Hapus kata kunci';

  @override
  String get cancel => 'Batal';

  @override
  String get searchTooltip => 'Cari';

  @override
  String get sortTooltip => 'Urutkan';

  @override
  String filterAll(int count) {
    return 'Semua ($count)';
  }

  @override
  String get inactiveSectionHeader => 'NONAKTIF';

  @override
  String get inactiveBadge => 'Nonaktif';

  @override
  String get emptyTitle => 'Belum ada langganan tercatat.';

  @override
  String get emptySubtitle => 'Catat langganan streaming, rumah tangga, atau tools kerjamu untuk melihat ringkasan pengeluaran di sini.';

  @override
  String get notFoundTitle => 'Tidak ditemukan';

  @override
  String get notFoundSubtitle => 'Coba kata kunci lain.';

  @override
  String get resetSearch => 'Reset Pencarian';

  @override
  String get sortTitle => 'Urutkan Langganan';

  @override
  String get sortNearestDueTitle => 'Jatuh tempo terdekat';

  @override
  String get sortNearestDueSubtitle => 'Urutkan dari tagihan yang paling dekat';

  @override
  String get sortHighestPriceTitle => 'Harga tertinggi';

  @override
  String get sortHighestPriceSubtitle => 'Urutkan dari nominal terbesar ke terkecil';

  @override
  String get sortLowestPriceTitle => 'Harga terendah';

  @override
  String get sortLowestPriceSubtitle => 'Urutkan dari nominal terkecil ke terbesar';

  @override
  String get sortNameAzTitle => 'Nama A-Z';

  @override
  String get sortNameAzSubtitle => 'Urutkan layanan berdasarkan abjad';

  @override
  String get quickAddHeader => 'PILIH CEPAT DARI PRESET';

  @override
  String get serviceName => 'Nama Layanan';

  @override
  String get serviceNameHint => 'Misal: Netflix, Spotify, IndiHome';

  @override
  String get priceAndCurrency => 'Harga & Mata Uang';

  @override
  String get billingCycle => 'Siklus Pembayaran';

  @override
  String get cycleWeekly => 'Mingguan';

  @override
  String get cycleMonthly => 'Bulanan';

  @override
  String get cycleYearly => 'Tahunan';

  @override
  String get cycleUnitWeekly => '/ minggu';

  @override
  String get cycleUnitMonthly => '/ bulan';

  @override
  String get cycleUnitYearly => '/ tahun';

  @override
  String get startDate => 'Tanggal Mulai';

  @override
  String get pickStartDateHelp => 'Pilih Tanggal Mulai';

  @override
  String get selectAction => 'Pilih';

  @override
  String nextDuePreview(String date) {
    return 'Jatuh tempo: $date';
  }

  @override
  String get categoryLabel => 'Kategori';

  @override
  String get newCategoryAction => 'Kategori Baru';

  @override
  String get selectCategoryHint => 'Pilih Kategori';

  @override
  String get categoryRequiredError => 'Kategori wajib dipilih';

  @override
  String get enableReminder => 'Aktifkan Pengingat';

  @override
  String get remindBeforeLabel => 'Ingatkan sebelum jatuh tempo:';

  @override
  String get notesLabel => 'Catatan';

  @override
  String get notesHint => 'Catatan opsional (misal: nomor pelanggan)';

  @override
  String get monthlyEquivalentColon => 'Ekuivalen bulanan:';

  @override
  String get saveSubscription => 'Simpan Langganan';

  @override
  String get saveChanges => 'Simpan Perubahan';

  @override
  String get requiredField => 'Wajib diisi';

  @override
  String get invalidPrice => 'Harga harus angka positif';

  @override
  String get savedSuccess => 'Berhasil disimpan!';

  @override
  String get deletedSuccess => 'Berhasil dihapus.';

  @override
  String get subscriptionNotFound => 'Langganan tidak ditemukan.';

  @override
  String get goBack => 'Kembali';

  @override
  String get uncategorized => 'Tanpa Kategori';

  @override
  String get statusActiveTitle => 'Status: Aktif';

  @override
  String get statusPausedTitle => 'Status: Nonaktif (Di-pause)';

  @override
  String get statusActiveSubtitle => 'Dihitung ke total bulanan & kirim pengingat';

  @override
  String get statusPausedSubtitle => 'Tidak dihitung ke total bulanan';

  @override
  String get monthlyEquivalent => 'Ekuivalen Bulanan';

  @override
  String get yearlyEquivalent => 'Ekuivalen Tahunan';

  @override
  String get billingDate => 'Tanggal Jatuh Tempo';

  @override
  String get reminderLabel => 'Pengingat';

  @override
  String get reminderActiveSameDay => 'Aktif (Hari H)';

  @override
  String reminderActiveDaysBefore(int days) {
    return 'Aktif ($days hari sebelum)';
  }

  @override
  String get reminderOff => 'Mati';

  @override
  String get deleteSubscription => 'Hapus Langganan';

  @override
  String get deleteTitle => 'Hapus Langganan?';

  @override
  String deleteConfirmMessage(String name) {
    return 'Langganan \"$name\" akan dihapus dari daftar. Tindakan ini tidak bisa dibatalkan.';
  }

  @override
  String get deleteAction => 'Hapus';

  @override
  String toggleStatusError(String message) {
    return 'Gagal mengubah status: $message';
  }

  @override
  String get subscriptionActivated => 'Langganan diaktifkan.';

  @override
  String get subscriptionPaused => 'Langganan dinonaktifkan.';

  @override
  String deleteError(String message) {
    return 'Gagal menghapus: $message';
  }

  @override
  String get urgencyOverdue => 'Terlambat';

  @override
  String get urgencyToday => 'Hari ini';

  @override
  String get urgencyTomorrow => 'Besok';

  @override
  String urgencyInDays(int days) {
    return '$days hari lagi';
  }

  @override
  String get relativeToday => 'Hari ini';

  @override
  String get relativeTomorrow => 'Besok';

  @override
  String get relativeYesterday => 'Kemarin';

  @override
  String relativeInDays(int days) {
    return '$days hari lagi';
  }

  @override
  String relativeDaysAgo(int days) {
    return '$days hari lalu';
  }

  @override
  String countdownOverdue(int days) {
    return 'Terlambat $days hari';
  }

  @override
  String get countdownDueToday => 'Jatuh tempo hari ini';

  @override
  String get countdownDueTomorrow => 'Jatuh tempo besok';

  @override
  String countdownInDays(int days) {
    return '$days hari lagi';
  }

  @override
  String get reminderChipSameDay => 'Hari H';

  @override
  String reminderChipDaysBefore(int days) {
    return 'H-$days';
  }

  @override
  String get reminderDetailSameDay => 'Pada hari tanggal penagihan pukul 09.00';

  @override
  String reminderDetailDaysBefore(int days) {
    return '$days hari sebelum jatuh tempo pukul 09.00';
  }

  @override
  String get categoriesTitle => 'Kategori';

  @override
  String get addCategoryTooltip => 'Tambah Kategori';

  @override
  String get newButton => 'Baru';

  @override
  String categoriesLoadError(String error) {
    return 'Gagal memuat kategori: $error';
  }

  @override
  String get categoryBuiltInBadge => 'Bawaan';

  @override
  String get categoryCustomBadge => 'Kustom';

  @override
  String get categoryCustomIconBadge => 'Ikon Kustom';

  @override
  String editItemTooltip(String name) {
    return 'Edit $name';
  }

  @override
  String deleteItemTooltip(String name) {
    return 'Hapus $name';
  }

  @override
  String get deleteCategoryTitle => 'Hapus Kategori?';

  @override
  String deleteCategoryBody(String name) {
    return 'Kategori \"$name\" akan dihapus. Langganan yang memakai kategori ini tetap aman dan tidak ikut terhapus.';
  }

  @override
  String categoryDeletedSnackBar(String name) {
    return 'Kategori \"$name\" dihapus.';
  }

  @override
  String get categoryEditorEditTitle => 'Edit Kategori';

  @override
  String get categoryEditorCreateTitle => 'Tambah Kategori Baru';

  @override
  String get categoryEditorDefaultSubtitle => 'Sesuaikan warna atau unggah ikon kustom untuk kategori ini.';

  @override
  String get categoryEditorCustomSubtitle => 'Buat kategori sendiri dan unggah gambar ikon bila diinginkan.';

  @override
  String get categoryUploadIcon => 'Upload Ikon';

  @override
  String get categoryChangeIcon => 'Ganti Ikon';

  @override
  String get categoryRemoveIcon => 'Hapus Ikon';

  @override
  String get categoryIconHelperDefault => 'Opsional. Jika dihapus, kembali memakai ikon bawaan.';

  @override
  String get categoryIconHelperCustom => 'Opsional. Jika tidak unggah ikon, otomatis memakai ikon Lainnya.';

  @override
  String get categoryNameLabel => 'Nama Kategori';

  @override
  String get categoryNameHint => 'Contoh: Gym & Kebugaran';

  @override
  String get categoryNameLockedHelper => 'Nama kategori bawaan tidak dapat diubah.';

  @override
  String get categoryNameRequired => 'Nama kategori wajib diisi';

  @override
  String get categoryAccentColor => 'Warna Aksen';

  @override
  String categoryPickColorSemantic(String hex) {
    return 'Pilih warna $hex';
  }

  @override
  String get categoryPickImageError => 'Gagal memilih berkas gambar. Silakan coba lagi.';

  @override
  String get categorySaveButton => 'Simpan Kategori';

  @override
  String get catStreaming => 'Streaming';

  @override
  String get catProductivity => 'Produktivitas';

  @override
  String get catHousehold => 'Rumah Tangga';

  @override
  String get catHealth => 'Kesehatan';

  @override
  String get catGaming => 'Gaming';

  @override
  String get catEducation => 'Pendidikan';

  @override
  String get catCloudHosting => 'Cloud & Hosting';

  @override
  String get catOther => 'Lainnya';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get settingsSectionGeneral => 'PREFERENSI UMUM';

  @override
  String get settingsSectionData => 'DATA & CADANGAN';

  @override
  String get settingsSectionPrivacy => 'PRIVASI & TENTANG';

  @override
  String get settingsLanguageTitle => 'Bahasa';

  @override
  String get settingsLanguageSubtitle => 'Pilih bahasa tampilan aplikasi';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get settingsLanguageChanged => 'Bahasa diubah ke Bahasa Indonesia.';

  @override
  String get settingsPrimaryCurrency => 'Mata Uang Utama';

  @override
  String get settingsCurrencySheetTitle => 'Pilih Mata Uang Utama';

  @override
  String get settingsCurrencySheetSubtitle => 'Seluruh ringkasan pengeluaran akan dikonversi ke mata uang ini.';

  @override
  String settingsCurrencyChanged(String code) {
    return 'Mata uang utama diubah ke $code.';
  }

  @override
  String get settingsRatesLoading => 'Memuat kurs referensi...';

  @override
  String get settingsRatesUnavailable => 'Kurs offline belum tersedia';

  @override
  String settingsRatesOffline(String time) {
    return 'Mode offline (terakhir $time)';
  }

  @override
  String settingsRatesUpdated(String time) {
    return 'Kurs diperbarui $time';
  }

  @override
  String get settingsRefreshRates => 'Perbarui Kurs';

  @override
  String get settingsRatesRefreshed => 'Kurs mata uang berhasil diperbarui.';

  @override
  String get settingsRatesStale => 'Koneksi tidak tersedia. Menggunakan kurs offline tersimpan.';

  @override
  String get settingsAppearance => 'Tema Tampilan';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get settingsDefaultReminder => 'Pengingat Default';

  @override
  String get settingsDefaultReminderSubtitle => 'Jadwal pengingat awal untuk langganan baru';

  @override
  String get settingsReminderSheetTitle => 'Pengingat Default';

  @override
  String get settingsReminderSheetSubtitle => 'Jadwal pengingat bawaan saat Anda menambahkan langganan baru.';

  @override
  String settingsDefaultReminderChanged(String label) {
    return 'Pengingat default diatur ke $label.';
  }

  @override
  String get settingsManageCategories => 'Kelola Kategori';

  @override
  String get settingsManageCategoriesSubtitle => 'Tambah kategori kustom & unggah ikon';

  @override
  String get settingsNotificationPermission => 'Izin Notifikasi';

  @override
  String get settingsNotificationChecking => 'Memeriksa status izin...';

  @override
  String get settingsNotificationActiveSubtitle => 'Aktif - Pengingat lokal terjadwal pukul 09.00';

  @override
  String get settingsNotificationDisabledSubtitle => 'Belum diizinkan - Ketuk untuk mengaktifkan';

  @override
  String get settingsStatusActive => 'Aktif';

  @override
  String get settingsStatusSetup => 'Atur';

  @override
  String get settingsNotificationSynced => 'Izin notifikasi aktif. Seluruh pengingat telah disinkronkan.';

  @override
  String get settingsNotificationEnabled => 'Pengingat tagihan berhasil diaktifkan.';

  @override
  String get settingsNotificationDenied => 'Izin notifikasi ditolak. Anda dapat mengaktifkannya melalui pengaturan perangkat.';

  @override
  String get settingsExportCsvTitle => 'Ekspor Data (CSV)';

  @override
  String get settingsExportCsvSubtitle => 'Simpan atau bagikan seluruh daftar langganan';

  @override
  String get settingsExportCsvError => 'Gagal mengekspor data ke CSV. Silakan coba lagi.';

  @override
  String get settingsDeleteAllTitle => 'Hapus Semua Data';

  @override
  String get settingsDeleteAllSubtitle => 'Hapus permanen semua langganan, cache kurs, dan pengingat';

  @override
  String get settingsDeleteAllDialogTitle => 'Hapus Semua Data?';

  @override
  String get settingsDeleteAllDialogBody => 'Tindakan ini akan menghapus seluruh catatan langganan, cache kurs lokal, dan membatalkan semua pengingat terjadwal secara permanen.';

  @override
  String settingsDeleteAllConfirmPrompt(String keyword) {
    return 'Ketik $keyword untuk mengonfirmasi:';
  }

  @override
  String get settingsDeleteAllKeyword => 'HAPUS';

  @override
  String get settingsDeleteAllConfirmButton => 'Hapus Permanen';

  @override
  String get settingsDeleteAllSuccess => 'Seluruh data langganan dan cache kurs berhasil dihapus.';

  @override
  String get settingsDeleteAllError => 'Gagal menghapus seluruh data. Silakan coba lagi.';

  @override
  String get settingsLocalPrivacyTitle => 'Privasi Lokal';

  @override
  String get settingsLocalPrivacySubtitle => '100% tersimpan lokal di SQLite tanpa pelacakan';

  @override
  String get settingsRateSourceTitle => 'Sumber Kurs';

  @override
  String get settingsRateSourceSubtitle => 'European Central Bank via Frankfurter API v2';

  @override
  String get settingsSupportTitle => 'Dukung SubWise';

  @override
  String get settingsSupportSubtitle => 'Traktir kopi atau lihat tautan developer di Lynk.id';

  @override
  String get settingsSourceCodeTitle => 'Open Source (GPL-3.0)';

  @override
  String get settingsSourceCodeSubtitle => 'Lihat & audit kode sumber di GitHub';

  @override
  String settingsLinkCopied(String url) {
    return 'Tautan disalin ke clipboard: $url';
  }

  @override
  String get settingsAppVersion => 'Versi Aplikasi';

  @override
  String get privacySheetTitle => 'Privasi Lokal SubWise';

  @override
  String get privacySheetSubtitle => 'Dirancang dengan arsitektur local-first agar catatan keuangan tetap menjadi milik Anda sepenuhnya.';

  @override
  String get privacyItem1Title => 'Penyimpanan SQLite 100% Lokal';

  @override
  String get privacyItem1Desc => 'Seluruh daftar langganan, kategori, dan catatan disimpan langsung di basis data pada perangkat Anda.';

  @override
  String get privacyItem2Title => 'Tanpa Akun & Tanpa Pelacakan';

  @override
  String get privacyItem2Desc => 'SubWise tidak mengumpulkan analitik penggunaan, identitas pribadi, maupun menyinkronkan data Anda ke server cloud.';

  @override
  String get privacyItem3Title => 'Permintaan Kurs Anonim';

  @override
  String get privacyItem3Desc => 'Koneksi internet hanya digunakan untuk mengambil kurs referensi European Central Bank melalui Frankfurter API v2 tanpa parameter identitas.';

  @override
  String get privacyItem4Title => 'Ikon Kategori Lokal';

  @override
  String get privacyItem4Desc => 'Unggah gambar ikon kategori memakai pemilih sistem (Photo Picker) tanpa izin penyimpanan dan disimpan privat di perangkat Anda.';

  @override
  String get gotIt => 'Mengerti';

  @override
  String get rationaleTitle => 'Jangan Lewatkan Tagihan Berulang';

  @override
  String get rationaleBody => 'Aktifkan pengingat lokal agar Anda selalu sempat meninjau atau membatalkan langganan sebelum perpanjangan otomatis.';

  @override
  String get rationaleFeature1Title => 'Pengingat Tepat Pukul 09.00';

  @override
  String get rationaleFeature1Desc => 'Dikirim sesuai waktu lokal perangkat beberapa hari sebelum jatuh tempo.';

  @override
  String get rationaleFeature2Title => '100% Privasi di Perangkat';

  @override
  String get rationaleFeature2Desc => 'Seluruh jadwal dibuat secara lokal tanpa server pelacakan maupun akun cloud.';

  @override
  String get rationaleFeature3Title => 'Kendali Penuh di Tangan Anda';

  @override
  String get rationaleFeature3Desc => 'Atur hari pengingat per langganan atau nonaktifkan kapan saja melalui Pengaturan.';

  @override
  String get rationaleAllow => 'Izinkan Pengingat';

  @override
  String get rationaleLater => 'Nanti Saja';

  @override
  String get currencyNameIDR => 'Rupiah Indonesia';

  @override
  String get currencyNameUSD => 'Dolar Amerika Serikat';

  @override
  String get currencyNameEUR => 'Euro';

  @override
  String get currencyNameSGD => 'Dolar Singapura';

  @override
  String get currencyNameGBP => 'Pound Sterling';

  @override
  String get currencyNameJPY => 'Yen Jepang';

  @override
  String get currencyNameAUD => 'Dolar Australia';

  @override
  String get currencyNameMYR => 'Ringgit Malaysia';

  @override
  String get notifChannelName => 'Pengingat Tagihan';

  @override
  String get notifChannelDesc => 'Pengingat otomatis sebelum tanggal perpanjangan langganan';

  @override
  String notifBillTitle(String name) {
    return 'Tagihan $name segera jatuh tempo';
  }

  @override
  String notifBillBodyToday(String amount) {
    return 'Perpanjangan sebesar $amount jatuh tempo hari ini.';
  }

  @override
  String notifBillBodyInDays(String amount, int days) {
    return 'Perpanjangan sebesar $amount dalam $days hari.';
  }
}
