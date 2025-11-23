import 'package:flutter/material.dart';
import '../models/prediction.dart';

class ResultScreen extends StatelessWidget {
  final Prediction prediction;

  const ResultScreen({super.key, required this.prediction});

  Color _getSegmentColor(int segmentId) {
    switch (segmentId) {
      case 0:
        return Colors.blue;
      case 1:
        return Colors.purple;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getSegmentIcon(int segmentId) {
    switch (segmentId) {
      case 0:
        return Icons.savings;
      case 1:
        return Icons.stars;
      case 2:
        return Icons.warning;
      case 3:
        return Icons.diamond;
      default:
        return Icons.person;
    }
  }

  String _formatNumber(dynamic value, {int decimals = 0}) {
    if (value == null) return '0';
    if (value is num) {
      return value.toStringAsFixed(decimals);
    }
    if (value is String) {
      final numValue = num.tryParse(value);
      if (numValue != null) {
        return numValue.toStringAsFixed(decimals);
      }
    }
    return value.toString();
  }

  String _formatCurrency(dynamic value) {
    if (value == null) return '\$0';
    num? number;
    if (value is num) {
      number = value;
    } else if (value is String) {
      number = num.tryParse(value);
    }

    if (number != null) {
      return '\$${number.toStringAsFixed(0).replaceAllMapped(
            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
            (Match m) => '${m[1]},',
          )}';
    }
    return '\$$value';
  }

  @override
  Widget build(BuildContext context) {
    final color = _getSegmentColor(prediction.segmentId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Prediction Result'),
        backgroundColor: color,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  elevation: 4,
                  color: color,
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        Icon(
                          _getSegmentIcon(prediction.segmentId),
                          size: 60,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 15),
                        Text(
                          prediction.segmentName,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Confidence: ${prediction.confidence.toStringAsFixed(1)}%',
                            style: const TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Input Data',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        _buildDataRow(
                          'Age',
                          '${prediction.inputData['age'] ?? 0} years',
                          Icons.cake,
                        ),
                        const Divider(),
                        _buildDataRow(
                          'Annual Income',
                          _formatCurrency(
                              prediction.inputData['annual_income']),
                          Icons.attach_money,
                        ),
                        const Divider(),
                        _buildDataRow(
                          'Spending Score',
                          '${prediction.inputData['spending_score'] ?? 0}/100',
                          Icons.shopping_cart,
                        ),
                        const Divider(),
                        _buildDataRow(
                          'Purchase Frequency',
                          '${prediction.inputData['purchase_frequency'] ?? 0} per year',
                          Icons.repeat,
                        ),
                        const Divider(),
                        _buildDataRow(
                          'Recency',
                          '${prediction.inputData['recency_days'] ?? 0} days',
                          Icons.calendar_today,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Segment Profile',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        _buildDataRow(
                          'Customers in Segment',
                          '${prediction.profile.count}',
                          Icons.people,
                        ),
                        const Divider(),
                        _buildDataRow(
                          'Avg Age',
                          '${prediction.profile.avgAge.toStringAsFixed(1)} years',
                          Icons.cake,
                        ),
                        const Divider(),
                        _buildDataRow(
                          'Avg Income',
                          _formatCurrency(prediction.profile.avgIncome),
                          Icons.attach_money,
                        ),
                        const Divider(),
                        _buildDataRow(
                          'Avg Spending Score',
                          '${prediction.profile.avgSpendingScore.toStringAsFixed(1)}/100',
                          Icons.shopping_cart,
                        ),
                        const Divider(),
                        _buildDataRow(
                          'Avg Purchase Frequency',
                          '${prediction.profile.avgPurchaseFrequency.toStringAsFixed(1)}/year',
                          Icons.repeat,
                        ),
                        const Divider(),
                        _buildDataRow(
                          'Avg Recency',
                          '${prediction.profile.avgRecencyDays.toStringAsFixed(1)} days',
                          Icons.calendar_today,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.arrow_back),
                  label: const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Text(
                      'Predict Another',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDataRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
