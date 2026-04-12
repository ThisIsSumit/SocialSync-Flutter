import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social_sync/providers/auth_provider.dart';
import 'package:social_sync/providers/reports_provider.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: Consumer2<AuthProvider, ReportsProvider>(
        builder: (context, auth, reports, _) {
          final hasError =
              reports.errorMessage != null && reports.errorMessage!.isNotEmpty;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Generate CSV Report',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      _DateField(
                        label: 'Start Date',
                        value: _startDate,
                        onTap: () => _pickDate(isStart: true),
                      ),
                      const SizedBox(height: 12),
                      _DateField(
                        label: 'End Date',
                        value: _endDate,
                        onTap: () => _pickDate(isStart: false),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        key: const Key('generateReportButton'),
                        onPressed: reports.isGenerating
                            ? null
                            : () => _generate(auth: auth, reports: reports),
                        icon: reports.isGenerating
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.auto_graph),
                        label: const Text('Generate'),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              key: const Key('downloadReportButton'),
                              onPressed: reports.isSaving || !reports.hasData
                                  ? null
                                  : () => _downloadReport(reports),
                              icon: reports.isSaving
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.download),
                              label: const Text('Download CSV'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              key: const Key('shareReportButton'),
                              onPressed: reports.savedFilePath == null
                                  ? null
                                  : () => _shareReport(reports),
                              icon: const Icon(Icons.share),
                              label: const Text('Share'),
                            ),
                          ),
                        ],
                      ),
                      if (reports.savedFilePath != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Saved: ${reports.savedFilePath}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (hasError)
                _ErrorCard(
                  message: reports.errorMessage!,
                  onRetry: () => _generate(auth: auth, reports: reports),
                )
              else if (!reports.isGenerating && reports.previewRows.isEmpty)
                const _EmptyCard()
              else
                _PreviewTable(rows: reports.previewRows),
            ],
          );
        },
      ),
    );
  }

  Future<void> _pickDate({required bool isStart}) async {
    final DateTime now = DateTime.now();
    final DateTime initialDate = isStart
        ? (_startDate ?? now)
        : (_endDate ?? _startDate ?? now);

    final DateTime firstDate = DateTime(now.year - 5);
    final DateTime lastDate = DateTime(now.year + 1);

    final selected = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (selected == null) return;
    setState(() {
      if (isStart) {
        _startDate = selected;
      } else {
        _endDate = selected;
      }
    });
  }

  Future<void> _generate({
    required AuthProvider auth,
    required ReportsProvider reports,
  }) async {
    final messenger = ScaffoldMessenger.of(context);

    if (_startDate == null || _endDate == null) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Please select both start and end dates.'),
        ),
      );
      return;
    }

    if (auth.token == null || auth.token!.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('You are not authenticated. Please log in again.'),
        ),
      );
      return;
    }

    await reports.generateReport(
      token: auth.token!,
      startDate: _startDate!,
      endDate: _endDate!,
    );
  }

  Future<void> _downloadReport(ReportsProvider reports) async {
    await reports.saveReport();
    if (!mounted) return;

    if (reports.savedFilePath != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Report downloaded successfully.')),
      );
    }
  }

  Future<void> _shareReport(ReportsProvider reports) async {
    await reports.shareSavedReport();
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: const Icon(Icons.calendar_today),
        ),
        child: Text(_formatDate(value)),
      ),
    );
  }

  String _formatDate(DateTime? value) {
    if (value == null) return 'Select date';
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }
}

class _PreviewTable extends StatelessWidget {
  final List<List<String>> rows;

  const _PreviewTable({required this.rows});

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const _EmptyCard();
    }

    final header = rows.first;
    final body = rows.skip(1).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Preview (Top 10 rows)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: header
                    .map((item) => DataColumn(label: Text(item)))
                    .toList(),
                rows: body
                    .map(
                      (line) => DataRow(
                        cells: line
                            .map(
                              (cell) => DataCell(
                                SizedBox(width: 140, child: Text(cell)),
                              ),
                            )
                            .toList(),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.table_chart, size: 40, color: Colors.grey),
            SizedBox(height: 8),
            Text('Generate a report to preview CSV rows.'),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorCard({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Something went wrong',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(message),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
