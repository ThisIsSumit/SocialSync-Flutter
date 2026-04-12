import 'dart:typed_data';

class ReportCsvResponse {
  final Uint8List bytes;
  final String fileName;

  const ReportCsvResponse({required this.bytes, required this.fileName});

  String get csvContent => String.fromCharCodes(bytes);
}
