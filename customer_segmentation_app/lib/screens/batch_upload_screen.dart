import 'dart:html' as html;
import 'package:flutter/material.dart';
import '../services/batch_service.dart';
import '../services/export_service.dart';
import '../services/history_service.dart';
import '../models/customer.dart';

class BatchUploadScreen extends StatefulWidget {
  const BatchUploadScreen({super.key});

  @override
  State<BatchUploadScreen> createState() => _BatchUploadScreenState();
}

class _BatchUploadScreenState extends State<BatchUploadScreen> {
  final BatchService _batchService = BatchService();
  final ExportService _exportService = ExportService();
  final HistoryService _historyService = HistoryService();

  List<Customer>? _customers;
  List<BatchPredictionResult>? _results;
  bool _isProcessing = false;
  double _progress = 0.0;
  String? _errorMessage;

  Future<void> _pickAndUploadFile() async {
    setState(() {
      _errorMessage = null;
      _customers = null;
      _results = null;
    });

    try {
      final customers = await _batchService.pickAndParseCsvFile();

      if (customers == null || customers.isEmpty) {
        setState(() {
          _errorMessage = 'No valid customer data found in the file';
        });
        return;
      }

      setState(() {
        _customers = customers;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✓ Loaded ${customers.length} customers'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _processBatch() async {
    if (_customers == null || _customers!.isEmpty) {
      return;
    }

    setState(() {
      _isProcessing = true;
      _progress = 0.0;
      _errorMessage = null;
    });

    try {
      final results = await _batchService.predictBatch(
        _customers!,
        onProgress: (current, total) {
          setState(() {
            _progress = current / total;
          });
        },
      );

      setState(() {
        _results = results;
        _isProcessing = false;
      });

      // Save successful predictions to history
      for (final result in results) {
        if (result.success && result.prediction != null) {
          await _historyService.addToHistory(
            result.customer,
            result.prediction!,
          );
        }
      }

      if (mounted) {
        final successCount = results.where((r) => r.success).length;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                '✓ Processed ${successCount}/${results.length} customers successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isProcessing = false;
      });
    }
  }

  Future<void> _exportResults() async {
    if (_results == null || _results!.isEmpty) {
      return;
    }

    try {
      final csvString = _batchService.generateCsvFromResults(_results!);

      // Trigger download
      final bytes = csvString.codeUnits;
      final blob = html.Blob([bytes], 'text/csv');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement()
        ..href = url
        ..download =
            'batch_predictions_${DateTime.now().millisecondsSinceEpoch}.csv'
        ..style.display = 'none';

      html.document.body?.append(anchor);
      anchor.click();
      anchor.remove();
      html.Url.revokeObjectUrl(url);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Results exported successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error exporting: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _downloadTemplate() {
    try {
      _exportService.downloadCsvTemplate();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Template downloaded'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error downloading template: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Color _getSegmentColor(String segmentName) {
    switch (segmentName.toLowerCase()) {
      case 'budget conscious':
        return Colors.blue;
      case 'high value loyal':
        return Colors.green;
      case 'potential churners':
        return Colors.orange;
      case 'premium shoppers':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Batch Upload'),
        elevation: 2,
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Instructions Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.info_outline,
                                  color: Colors.blue),
                              const SizedBox(width: 8),
                              Text(
                                'How to use Batch Upload',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text('1. Download the CSV template below'),
                          const Text('2. Fill in your customer data'),
                          const Text('3. Upload the completed CSV file'),
                          const Text('4. Process the batch to get predictions'),
                          const Text('5. Export results when complete'),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: _downloadTemplate,
                            icon: const Icon(Icons.download),
                            label: const Text('Download CSV Template'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Upload Section
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          ElevatedButton.icon(
                            onPressed:
                                _isProcessing ? null : _pickAndUploadFile,
                            icon: const Icon(Icons.upload_file),
                            label: const Text('Select CSV File'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 16,
                              ),
                            ),
                          ),
                          if (_errorMessage != null) ...[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.red.shade200),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline,
                                      color: Colors.red),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _errorMessage!,
                                      style: const TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  // Preview Section
                  if (_customers != null && _customers!.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Preview (${_customers!.length} customers)',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                ElevatedButton.icon(
                                  onPressed:
                                      _isProcessing ? null : _processBatch,
                                  icon: const Icon(Icons.play_arrow),
                                  label: const Text('Process Batch'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: DataTable(
                                columns: const [
                                  DataColumn(label: Text('Age')),
                                  DataColumn(label: Text('Income')),
                                  DataColumn(label: Text('Spending')),
                                  DataColumn(label: Text('Frequency')),
                                  DataColumn(label: Text('Recency')),
                                ],
                                rows: _customers!.take(5).map((customer) {
                                  return DataRow(cells: [
                                    DataCell(Text(customer.age.toString())),
                                    DataCell(
                                        Text('\$${customer.annualIncome}')),
                                    DataCell(Text(
                                        customer.spendingScore.toString())),
                                    DataCell(Text(
                                        customer.purchaseFrequency.toString())),
                                    DataCell(
                                        Text(customer.recencyDays.toString())),
                                  ]);
                                }).toList(),
                              ),
                            ),
                            if (_customers!.length > 5)
                              Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  '... and ${_customers!.length - 5} more',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        fontStyle: FontStyle.italic,
                                      ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  // Processing Progress
                  if (_isProcessing) ...[
                    const SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Text(
                              'Processing... ${(_progress * 100).toStringAsFixed(0)}%',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 16),
                            LinearProgressIndicator(
                              value: _progress,
                              minHeight: 8,
                              backgroundColor: Colors.grey.shade200,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  // Results Section
                  if (_results != null && _results!.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Results',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                ElevatedButton.icon(
                                  onPressed: _exportResults,
                                  icon: const Icon(Icons.download),
                                  label: const Text('Export Results'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.purple,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: DataTable(
                                columns: const [
                                  DataColumn(label: Text('Age')),
                                  DataColumn(label: Text('Income')),
                                  DataColumn(label: Text('Segment')),
                                  DataColumn(label: Text('Confidence')),
                                  DataColumn(label: Text('Status')),
                                ],
                                rows: _results!.map((result) {
                                  final success = result.success;
                                  final customer = result.customer;
                                  final prediction = result.prediction;
                                  final error = result.error;

                                  return DataRow(cells: [
                                    DataCell(Text(customer.age.toString())),
                                    DataCell(
                                        Text('\$${customer.annualIncome}')),
                                    DataCell(
                                      success && prediction != null
                                          ? Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 6,
                                              ),
                                              decoration: BoxDecoration(
                                                color: _getSegmentColor(
                                                        prediction.segmentName)
                                                    .withOpacity(0.2),
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                                border: Border.all(
                                                  color: _getSegmentColor(
                                                      prediction.segmentName),
                                                ),
                                              ),
                                              child: Text(
                                                prediction.segmentName,
                                                style: TextStyle(
                                                  color: _getSegmentColor(
                                                      prediction.segmentName),
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            )
                                          : const Text('-'),
                                    ),
                                    DataCell(
                                      success && prediction != null
                                          ? Text(
                                              '${prediction.confidence.toStringAsFixed(1)}%')
                                          : const Text('-'),
                                    ),
                                    DataCell(
                                      Row(
                                        children: [
                                          Icon(
                                            success
                                                ? Icons.check_circle
                                                : Icons.error,
                                            color: success
                                                ? Colors.green
                                                : Colors.red,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            success ? 'Success' : 'Failed',
                                            style: TextStyle(
                                              color: success
                                                  ? Colors.green
                                                  : Colors.red,
                                              fontSize: 12,
                                            ),
                                          ),
                                          if (!success && error != null) ...[
                                            const SizedBox(width: 4),
                                            Tooltip(
                                              message: error,
                                              child: const Icon(
                                                Icons.info_outline,
                                                size: 14,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ]);
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildResultsSummary(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultsSummary() {
    if (_results == null || _results!.isEmpty) return const SizedBox();

    final successCount = _results!.where((r) => r.success).length;
    final failCount = _results!.length - successCount;

    final segmentCounts = <String, int>{};
    for (final result in _results!) {
      if (result.success && result.prediction != null) {
        final prediction = result.prediction!;
        segmentCounts[prediction.segmentName] =
            (segmentCounts[prediction.segmentName] ?? 0) + 1;
      }
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Summary',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Successful',
                  successCount.toString(),
                  Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Failed',
                  failCount.toString(),
                  Colors.red,
                ),
              ),
            ],
          ),
          if (segmentCounts.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Segment Distribution',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            ...segmentCounts.entries.map((entry) {
              final percentage =
                  (entry.value / successCount * 100).toStringAsFixed(1);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _getSegmentColor(entry.key),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(entry.key)),
                    Text(
                      '${entry.value} ($percentage%)',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}
