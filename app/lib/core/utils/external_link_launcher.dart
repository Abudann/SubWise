import 'dart:io';

import 'package:flutter/services.dart';

/// Opens trusted external HTTPS URLs in the system browser without requiring
/// extra plugin dependencies or broad device permissions.
abstract final class ExternalLinkLauncher {
  static const MethodChannel _channel = MethodChannel(
    'com.subwise.subwise/file_export',
  );

  /// Launches [url] in the system browser. Returns `true` if handed off
  /// successfully, or `false` if unavailable (e.g., in headless tests).
  static Future<bool> openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      return false;
    }

    if (Platform.isAndroid) {
      try {
        final opened = await _channel.invokeMethod<bool>(
          'openExternalUrl',
          <String, Object>{'url': url},
        );
        return opened ?? false;
      } on MissingPluginException {
        return false;
      } catch (_) {
        return false;
      }
    }

    if (Platform.isLinux) {
      try {
        final result = await Process.run('xdg-open', <String>[url]);
        return result.exitCode == 0;
      } catch (_) {
        return false;
      }
    }

    return false;
  }
}
