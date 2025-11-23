import 'dart:convert';
import 'dart:html' as html;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import '../services/history_service.dart';

class ExportService {
  final HistoryService _historyService = HistoryService();

  Future<void> exportHistoryToCsv() async {
    try {
      final history = await _historyService.getHistory();

      if (history.isEmpty) {
        throw Exception('No history to export');
      }

      final List<List<dynamic>> rows = [
        [
          'Date',
          'Time',
          'Age',
          'Annual Income',
          'Spending Score',
          'Purchase Frequency',
          'Recency Days',
          'Segment',
          'Segment ID',
          'Confidence %',
        ]
      ];

      for (final entry in history) {
        rows.add([
          DateFormat('yyyy-MM-dd').format(entry.timestamp),
          DateFormat('HH:mm:ss').format(entry.timestamp),
          entry.customer.age,
          entry.customer.annualIncome,
          entry.customer.spendingScore,
          entry.customer.purchaseFrequency,
          entry.customer.recencyDays,
          entry.prediction.segmentName,
          entry.prediction.segmentId,
          entry.prediction.confidence.toStringAsFixed(2),
        ]);
      }

      final csvString = const ListToCsvConverter().convert(rows);
      final fileName =
          'prediction_history_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv';

      _downloadFile(csvString, fileName, 'text/csv');
    } catch (e) {
      rethrow;
    }
  }

  Future<void> exportAnalyticsToJson() async {
    try {
      final history = await _historyService.getHistory();
      final segmentCounts = await _historyService.getSegmentCounts();

      if (history.isEmpty) {
        throw Exception('No data to export');
      }

      final avgConfidence =
          history.map((e) => e.prediction.confidence).reduce((a, b) => a + b) /
              history.length;

      final Map<String, dynamic> analytics = {
        'export_date': DateTime.now().toIso8601String(),
        'total_predictions': history.length,
        'average_confidence': double.parse(avgConfidence.toStringAsFixed(2)),
        'segment_distribution': segmentCounts,
        'recent_predictions': history
            .take(10)
            .map((e) => {
                  'timestamp': e.timestamp.toIso8601String(),
                  'segment': e.prediction.segmentName,
                  'confidence': e.prediction.confidence,
                  'customer': {
                    'age': e.customer.age,
                    'income': e.customer.annualIncome,
                    'spending_score': e.customer.spendingScore,
                  }
                })
            .toList(),
      };

      final jsonString = const JsonEncoder.withIndent('  ').convert(analytics);
      final fileName =
          'analytics_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.json';

      _downloadFile(jsonString, fileName, 'application/json');
    } catch (e) {
      rethrow;
    }
  }

  void _downloadFile(String content, String fileName, String mimeType) {
    if (kIsWeb) {
      final bytes = utf8.encode(content);
      final blob = html.Blob([bytes], mimeType);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement()
        ..href = url
        ..download = fileName
        ..style.display = 'none';

      html.document.body?.append(anchor);
      anchor.click();
      anchor.remove();
      html.Url.revokeObjectUrl(url);
    } else {
      // For mobile/desktop, would use path_provider and file system
      throw UnimplementedError(
          'File download not implemented for this platform');
    }
  }

  String generateCsvTemplate() {
    final List<List<String>> rows = [
      [
        'age',
        'annual_income',
        'spending_score',
        'purchase_frequency',
        'recency_days'
      ],
      ['25', '45000', '75', '12', '5'],
      ['35', '65000', '45', '6', '30'],
      ['42', '95000', '15', '2', '90'],
    ];

    return const ListToCsvConverter().convert(rows);
  }

  void downloadCsvTemplate() {
    final csvString = generateCsvTemplate();
    final fileName = 'customer_template.csv';
    _downloadFile(csvString, fileName, 'text/csv');
  }
}
