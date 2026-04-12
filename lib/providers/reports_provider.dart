import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:social_sync/models/report_models.dart';
import 'package:social_sync/services/api_exceptions.dart';
import 'package:social_sync/services/api_service.dart';
import 'package:social_sync/services/report_file_service.dart';

class ReportsProvider extends ChangeNotifier {
  final ApiService _apiService;
  final ReportFileService _fileService;

  ReportsProvider({ApiService? apiService, ReportFileService? fileService})
    : _apiService = apiService ?? ApiService(),
      _fileService = fileService ?? ReportFileService();

  bool _isGenerating = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _savedFilePath;
  String? _lastFileName;
  String _csvContent = '';
  List<List<String>> _previewRows = <List<String>>[];

  bool get isGenerating => _isGenerating;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String? get savedFilePath => _savedFilePath;
  bool get hasData => _csvContent.isNotEmpty;
  List<List<String>> get previewRows => _previewRows;

  Future<void> generateReport({
    required String token,
    required DateTime startDate,
    required DateTime endDate,
    bool analyticsReport = false,
  }) async {
    _errorMessage = null;
    _savedFilePath = null;

    if (endDate.isBefore(startDate)) {
      _errorMessage = 'End date must be on or after start date.';
      notifyListeners();
      return;
    }

    _isGenerating = true;
    notifyListeners();

    try {
      _apiService.setToken(token);
      final ReportCsvResponse response = await _apiService.downloadReportsCsv(
        startDate: startDate,
        endDate: endDate,
        analyticsReport: analyticsReport,
      );

      _csvContent = response.csvContent;
      _lastFileName = response.fileName;
      _previewRows = _parsePreviewRows(_csvContent);

      if (_previewRows.isEmpty) {
        _errorMessage =
            'Report generated, but it has no rows for the selected range.';
      }
    } on ValidationException catch (e) {
      _errorMessage = e.errors.values.join('\n');
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Unable to generate report right now. Please try again.';
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  Future<void> saveReport() async {
    if (_csvContent.isEmpty || _lastFileName == null) {
      _errorMessage = 'Generate a report before downloading.';
      notifyListeners();
      return;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final file = await _fileService.saveCsvFile(
        csvContent: _csvContent,
        fileName: _lastFileName!,
      );
      _savedFilePath = file.path;
    } catch (_) {
      _errorMessage = 'Failed to save report on this device.';
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> shareSavedReport() async {
    if (_savedFilePath == null || _savedFilePath!.isEmpty) {
      _errorMessage = 'Please download the report before sharing.';
      notifyListeners();
      return;
    }

    try {
      await _fileService.shareFile(_savedFilePath!);
    } catch (_) {
      _errorMessage = 'Could not open the share sheet. Please try again.';
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  List<List<String>> _parsePreviewRows(String csvContent) {
    try {
      final List<List<dynamic>> parsed = const CsvToListConverter(
        eol: '\n',
      ).convert(csvContent);
      if (parsed.isEmpty) return <List<String>>[];

      final List<List<dynamic>> limited = parsed.take(10).toList();
      return limited
          .map((row) => row.map((cell) => cell?.toString() ?? '').toList())
          .toList();
    } catch (_) {
      // Fallback for malformed CSV so users can still preview raw columns.
      final lines = csvContent
          .split(RegExp(r'\r?\n'))
          .where((line) => line.trim().isNotEmpty)
          .take(10)
          .toList();

      return lines.map((line) => line.split(',')).toList();
    }
  }
}
