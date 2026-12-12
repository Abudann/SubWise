import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart' as file_selector;
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';

/// Outcome of a CSV export action.
enum CsvExportStatus {
  /// Handed off to the platform share sheet.
  shared,

  /// Saved directly to a user-chosen or local device directory.
  saved,

  /// Cancelled by the user (for example dismissing a Save As dialog).
  cancelled,
}

/// Result returned by [SubscriptionCsvExporter] export operations.
class CsvExportOutcome {
  /// Creates a [CsvExportOutcome].
  const CsvExportOutcome({
    required this.status,
    this.savedPath,
  });

  /// Final outcome status.
  final CsvExportStatus status;

  /// Destination file path when [status] is [CsvExportStatus.saved].
  final String? savedPath;
}

/// Shared RFC-4180 CSV generator, local file saver, and share helper used by
/// Dashboard Quick Actions and Settings.
abstract final class SubscriptionCsvExporter {
  static const MethodChannel _androidExportChannel = MethodChannel(
    'com.subwise.subwise/file_export',
  );

  /// Default timestamped CSV filename, e.g. `subwise_export_20261124.csv`.
  static String defaultFileName([DateTime? now]) {
    final dateStamp = DateFormat('yyyyMMdd').format(now ?? DateTime.now());
    return 'subwise_export_$dateStamp.csv';
  }

  /// Builds an RFC-4180 compliant CSV string for [subscriptions].
  static String buildCsv(
    List<Subscription> subscriptions, {
    String languageCode = 'en',
  }) {
    final isIndonesian = languageCode == 'id';
    final headers = isIndonesian
        ? const <String>[
            'ID',
            'Nama',
            'Nominal',
            'Mata Uang',
            'Siklus',
            'Tanggal Tagihan Berikutnya',
            'Hari Pengingat',
            'Status',
            'Catatan',
          ]
        : const <String>[
            'ID',
            'Name',
            'Amount',
            'Currency',
            'Billing Cycle',
            'Next Billing Date',
            'Reminder Days',
            'Status',
            'Notes',
          ];
    final buffer = StringBuffer()..writeln(headers.join(','));
    final dateFormatter = DateFormat('yyyy-MM-dd');

    for (final sub in subscriptions) {
      final cycleLabel = isIndonesian
          ? sub.billingCycle.label
          : switch (sub.billingCycle) {
              BillingCycle.weekly => 'Weekly',
              BillingCycle.monthly => 'Monthly',
              BillingCycle.yearly => 'Yearly',
            };
      final statusLabel = isIndonesian
          ? (sub.isActive ? 'Aktif' : 'Nonaktif')
          : (sub.isActive ? 'Active' : 'Paused');
      final fields = <String>[
        sub.id.toString(),
        sub.name,
        sub.amount.toStringAsFixed(2),
        sub.currencyCode.trim().toUpperCase(),
        cycleLabel,
        dateFormatter.format(sub.nextBillingDate),
        sub.notifyDaysBefore.toString(),
        statusLabel,
        sub.notes ?? '',
      ];
      buffer.writeln(fields.map(_escapeField).join(','));
    }
    return buffer.toString();
  }

  /// Saves a UTF-8 BOM CSV file to a user-selected path (on desktop) or the
  /// device's Downloads/Documents directory (on mobile).
  static Future<CsvExportOutcome> saveToDevice({
    required List<Subscription> subscriptions,
    String languageCode = 'en',
  }) async {
    final csvContent = buildCsv(subscriptions, languageCode: languageCode);
    final bytes = utf8.encode('\uFEFF$csvContent');
    final fileName = defaultFileName();

    if (Platform.isAndroid) {
      try {
        final savedDisplayPath =
            await _androidExportChannel.invokeMethod<String>(
          'saveCsvToDownloads',
          <String, Object>{
            'fileName': fileName,
            'bytes': Uint8List.fromList(bytes),
          },
        );
        if (savedDisplayPath == null || savedDisplayPath.isEmpty) {
          return const CsvExportOutcome(status: CsvExportStatus.cancelled);
        }
        return CsvExportOutcome(
          status: CsvExportStatus.saved,
          savedPath: savedDisplayPath,
        );
      } on MissingPluginException {
        // Fall through to local directory save in widget/unit test harnesses.
      }
    }

    if (Platform.isLinux || Platform.isMacOS || Platform.isWindows) {
      try {
        final location = await file_selector.getSaveLocation(
          suggestedName: fileName,
          acceptedTypeGroups: const <file_selector.XTypeGroup>[
            file_selector.XTypeGroup(
              label: 'CSV',
              extensions: <String>['csv'],
            ),
          ],
        );
        if (location == null) {
          return const CsvExportOutcome(status: CsvExportStatus.cancelled);
        }
        final targetPath = location.path.toLowerCase().endsWith('.csv')
            ? location.path
            : '${location.path}.csv';
        File(targetPath).writeAsBytesSync(bytes, flush: true);
        return CsvExportOutcome(
          status: CsvExportStatus.saved,
          savedPath: targetPath,
        );
      } catch (_) {
        // Fall through to directory save below.
      }
    }

    Directory? targetDir;
    try {
      targetDir = await getDownloadsDirectory();
    } catch (_) {
      targetDir = null;
    }
    targetDir ??= await getApplicationDocumentsDirectory();

    final filePath = '${targetDir.path}/$fileName';
    File(filePath).writeAsBytesSync(bytes, flush: true);
    return CsvExportOutcome(
      status: CsvExportStatus.saved,
      savedPath: filePath,
    );
  }

  /// Writes a UTF-8 BOM CSV file to temporary storage and opens the system
  /// share sheet via [sharePlus]. On Linux desktop where `share_plus` does not
  /// support file sharing, falls back seamlessly to [saveToDevice].
  static Future<CsvExportOutcome> exportAndShare({
    required List<Subscription> subscriptions,
    required SharePlus sharePlus,
    String languageCode = 'en',
  }) async {
    if (Platform.isLinux && identical(sharePlus, SharePlus.instance)) {
      return saveToDevice(
        subscriptions: subscriptions,
        languageCode: languageCode,
      );
    }

    final csvContent = buildCsv(subscriptions, languageCode: languageCode);
    final directory = await getTemporaryDirectory();
    final filePath = '${directory.path}/${defaultFileName()}';
    final file = File(filePath)
      ..writeAsBytesSync(
        utf8.encode('\uFEFF$csvContent'),
        flush: true,
      );

    await sharePlus.share(
      ShareParams(
        files: <XFile>[XFile(file.path)],
        subject: languageCode == 'id'
            ? 'Cadangan Data SubWise'
            : 'SubWise Data Backup',
      ),
    );
    return const CsvExportOutcome(status: CsvExportStatus.shared);
  }

  static String _escapeField(String value) {
    final needsQuotes = value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuotes) {
      return value;
    }
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }
}
