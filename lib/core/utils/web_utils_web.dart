// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;

class WebUtils {
  static String createBlobUrl(List<int> bytes) {
    final blob = html.Blob([bytes]);
    return html.Url.createObjectUrlFromBlob(blob);
  }

  static void revokeBlobUrl(String url) {
    html.Url.revokeObjectUrl(url);
  }
}
