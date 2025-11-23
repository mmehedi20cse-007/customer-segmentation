import 'dart:convert';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/customer.dart';
import '../models/prediction.dart';
import '../services/api_service.dart';

class BatchPredictionResult {
  final Customer customer;
  final Prediction? prediction;
  final String? error;
  final int index;

  BatchPredictionResult({
    required this.customer,
    this.prediction,
    this.error,
    required this.index,
  });

  bool get success => prediction != null && error == null;
}

class BatchService {
  final ApiService _apiService = ApiService();

  Future<List<Customer>?> pickAndParseCsvFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) return null;

      final file = result.files.first;
      String csvString;

      if (kIsWeb) {
        if (file.bytes == null) return null;
        csvString = utf8.decode(file.bytes!);
      } else {
        if (file.path == null) return null;
        // For non-web platforms, you'd read from file.path
        return null;
      }

      return _parseCsvString(csvString);
    } catch (e) {
      print('Error picking file: $e');
      return null;
    }
  }

  List<Customer> _parseCsvString(String csvString) {
    final List<List<dynamic>> rows =
        const CsvToListConverter().convert(csvString);

    if (rows.isEmpty) return [];

    // Assume first row is header
    final headers =
        rows[0].map((e) => e.toString().toLowerCase().trim()).toList();
    final customers = <Customer>[];

    // Find column indices
    final ageIndex = _findColumnIndex(headers, ['age']);
    final incomeIndex =
        _findColumnIndex(headers, ['annual_income', 'income', 'annual income']);
    final scoreIndex = _findColumnIndex(
        headers, ['spending_score', 'score', 'spending score']);
    final freqIndex = _findColumnIndex(
        headers, ['purchase_frequency', 'frequency', 'purchases']);
    final recencyIndex =
        _findColumnIndex(headers, ['recency_days', 'recency', 'days']);

    if (ageIndex == -1 ||
        incomeIndex == -1 ||
        scoreIndex == -1 ||
        freqIndex == -1 ||
        recencyIndex == -1) {
      throw Exception(
          'CSV must contain columns: age, annual_income, spending_score, purchase_frequency, recency_days');
    }

    // Parse data rows
    for (int i = 1; i < rows.length; i++) {
      try {
        final row = rows[i];
        if (row.length <=
            [ageIndex, incomeIndex, scoreIndex, freqIndex, recencyIndex]
                .reduce((a, b) => a > b ? a : b)) {
          continue;
        }

        customers.add(Customer(
          age: _parseToInt(row[ageIndex]),
          annualIncome: _parseToDouble(row[incomeIndex]),
          spendingScore: _parseToInt(row[scoreIndex]),
          purchaseFrequency: _parseToInt(row[freqIndex]),
          recencyDays: _parseToInt(row[recencyIndex]),
        ));
      } catch (e) {
        print('Error parsing row $i: $e');
      }
    }

    return customers;
  }

  int _findColumnIndex(List<String> headers, List<String> possibleNames) {
    for (final name in possibleNames) {
      final index = headers.indexWhere((h) => h.contains(name));
      if (index != -1) return index;
    }
    return -1;
  }

  int _parseToInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.parse(value.replaceAll(',', '').trim());
    throw FormatException('Cannot parse $value to int');
  }

  double _parseToDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.parse(value.replaceAll(',', '').trim());
    throw FormatException('Cannot parse $value to double');
  }

  Future<List<BatchPredictionResult>> predictBatch(
    List<Customer> customers, {
    void Function(int current, int total)? onProgress,
  }) async {
    final results = <BatchPredictionResult>[];

    for (int i = 0; i < customers.length; i++) {
      try {
        final prediction = await _apiService.predictSegment(customers[i]);
        results.add(BatchPredictionResult(
          customer: customers[i],
          prediction: prediction,
          index: i,
        ));
      } catch (e) {
        results.add(BatchPredictionResult(
          customer: customers[i],
          error: e.toString(),
          index: i,
        ));
      }

      if (onProgress != null) {
        onProgress(i + 1, customers.length);
      }
    }

    return results;
  }

  String generateCsvFromResults(List<BatchPredictionResult> results) {
    final List<List<dynamic>> rows = [
      [
        'Index',
        'Age',
        'Annual Income',
        'Spending Score',
        'Purchase Frequency',
        'Recency Days',
        'Predicted Segment',
        'Segment ID',
        'Confidence %',
        'Status'
      ]
    ];

    for (final result in results) {
      rows.add([
        result.index + 1,
        result.customer.age,
        result.customer.annualIncome,
        result.customer.spendingScore,
        result.customer.purchaseFrequency,
        result.customer.recencyDays,
        result.prediction?.segmentName ?? 'Error',
        result.prediction?.segmentId ?? '',
        result.prediction?.confidence.toStringAsFixed(2) ?? '',
        result.error ?? 'Success',
      ]);
    }

    return const ListToCsvConverter().convert(rows);
  }
}
