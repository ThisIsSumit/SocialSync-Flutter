import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ReportFileService {
  Future<File> saveCsvFile({
    required String csvContent,
    required String fileName,
  }) async {
    final Directory? downloadsDirectory = await getDownloadsDirectory();
    final Directory appDirectory = await getApplicationDocumentsDirectory();
    final Directory targetDirectory = downloadsDirectory ?? appDirectory;

    if (!await targetDirectory.exists()) {
      await targetDirectory.create(recursive: true);
    }

    final file = File('${targetDirectory.path}/$fileName');
    return file.writeAsString(csvContent, flush: true);
  }

  Future<void> shareFile(String filePath) async {
    await SharePlus.instance.share(ShareParams(files: [XFile(filePath)]));
  }
}
