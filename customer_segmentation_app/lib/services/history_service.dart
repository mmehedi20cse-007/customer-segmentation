import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/prediction.dart';
import '../models/customer.dart';

class HistoryEntry {
  final String id;
  final DateTime timestamp;
  final Customer customer;
  final Prediction prediction;

  HistoryEntry({
    required this.id,
    required this.timestamp,
    required this.customer,
    required this.prediction,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'customer': customer.toJson(),
      'prediction': {
        'segment_id': prediction.segmentId,
        'segment_name': prediction.segmentName,
        'confidence': prediction.confidence,
        'profile': {
          'segment_id': prediction.profile.segmentId,
          'segment_name': prediction.profile.segmentName,
          'count': prediction.profile.count,
          'avg_age': prediction.profile.avgAge,
          'avg_income': prediction.profile.avgIncome,
          'avg_spending_score': prediction.profile.avgSpendingScore,
          'avg_purchase_frequency': prediction.profile.avgPurchaseFrequency,
          'avg_recency_days': prediction.profile.avgRecencyDays,
        },
        'input_data': prediction.inputData,
      },
    };
  }

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    return HistoryEntry(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      customer: Customer.fromJson(json['customer'] as Map<String, dynamic>),
      prediction:
          Prediction.fromJson(json['prediction'] as Map<String, dynamic>),
    );
  }
}

class HistoryService {
  static const String _historyKey = 'prediction_history';
  static const int _maxHistoryItems = 100;

  Future<List<HistoryEntry>> getHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getString(_historyKey);

      if (historyJson == null) return [];

      final List<dynamic> decoded = json.decode(historyJson);
      return decoded.map((item) => HistoryEntry.fromJson(item)).toList();
    } catch (e) {
      print('Error loading history: $e');
      return [];
    }
  }

  Future<void> addToHistory(Customer customer, Prediction prediction) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final history = await getHistory();

      final entry = HistoryEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        timestamp: DateTime.now(),
        customer: customer,
        prediction: prediction,
      );

      history.insert(0, entry);

      // Keep only the most recent items
      if (history.length > _maxHistoryItems) {
        history.removeRange(_maxHistoryItems, history.length);
      }

      final encoded = json.encode(history.map((e) => e.toJson()).toList());
      await prefs.setString(_historyKey, encoded);
    } catch (e) {
      print('Error saving to history: $e');
    }
  }

  Future<void> clearHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_historyKey);
    } catch (e) {
      print('Error clearing history: $e');
    }
  }

  Future<void> deleteEntry(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final history = await getHistory();

      history.removeWhere((entry) => entry.id == id);

      final encoded = json.encode(history.map((e) => e.toJson()).toList());
      await prefs.setString(_historyKey, encoded);
    } catch (e) {
      print('Error deleting entry: $e');
    }
  }

  Future<Map<String, int>> getSegmentCounts() async {
    try {
      final history = await getHistory();
      final counts = <String, int>{};

      for (final entry in history) {
        final segmentName = entry.prediction.segmentName;
        counts[segmentName] = (counts[segmentName] ?? 0) + 1;
      }

      return counts;
    } catch (e) {
      print('Error calculating segment counts: $e');
      return {};
    }
  }
}
