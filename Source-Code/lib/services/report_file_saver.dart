import 'report_file_saver_stub.dart'
    if (dart.library.html) 'report_file_saver_web.dart'
    as implementation;

Future<void> saveTextReport({
  required String fileName,
  required String content,
  required String mimeType,
}) => implementation.saveTextReport(
  fileName: fileName,
  content: content,
  mimeType: mimeType,
);

Future<void> printCurrentView() => implementation.printCurrentView();
