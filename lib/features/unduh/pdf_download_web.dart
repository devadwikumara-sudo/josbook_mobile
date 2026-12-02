import 'dart:async';
import 'dart:html' as html;
import 'dart:typed_data';

Future<void> downloadPdf(String fileName, Uint8List bytes) async {
  final blob = html.Blob([bytes], 'application/pdf');
  final url = html.Url.createObjectUrlFromBlob(blob);
  final link = html.AnchorElement(href: url)
    ..download = fileName
    ..style.display = 'none';

  html.document.body?.children.add(link);
  link.click();
  link.remove();
  Timer(const Duration(seconds: 1), () => html.Url.revokeObjectUrl(url));
}
