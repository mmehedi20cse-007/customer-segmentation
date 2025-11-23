import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/history_service.dart';

class ComparisonScreen extends StatefulWidget {
  const ComparisonScreen({super.key});

  @override
  State<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends State<ComparisonScreen> {
  final HistoryService _historyService = HistoryService();
  List<HistoryEntry> _history = [];
  Set<String> _selectedIds = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    final history = await _historyService.getHistory();
    setState(() {
      _history = history;
      _isLoading = false;
    });
  }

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

  List<HistoryEntry> get _selectedEntries {
    return _history.where((e) => _selectedIds.contains(e.id)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare Predictions'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          if (_selectedIds.length >= 2)
            TextButton(
              onPressed: () {
                setState(() => _selectedIds.clear());
              },
              child: const Text(
                'Clear',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _history.isEmpty
              ? const Center(
                  child: Text('No predictions to compare'),
                )
              : _selectedIds.length < 2
                  ? _buildSelectionView()
                  : _buildComparisonView(),
    );
  }

  Widget _buildSelectionView() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.blue.shade50,
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.blue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Select ${_selectedIds.isEmpty ? "2 or more" : "at least ${2 - _selectedIds.length} more"} predictions to compare',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _history.length,
                itemBuilder: (context, index) {
                  final entry = _history[index];
                  final isSelected = _selectedIds.contains(entry.id);
                  final color = _getSegmentColor(entry.prediction.segmentId);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    color: isSelected ? Colors.blue.shade50 : null,
                    child: CheckboxListTile(
                      value: isSelected,
                      onChanged: (bool? value) {
                        setState(() {
                          if (value == true) {
                            _selectedIds.add(entry.id);
                          } else {
                            _selectedIds.remove(entry.id);
                          }
                        });
                      },
                      secondary: CircleAvatar(
                        backgroundColor: color,
                        child: Text(
                          entry.prediction.segmentId.toString(),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      title: Text(
                        entry.prediction.segmentName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Age: ${entry.customer.age}, Income: \$${entry.customer.annualIncome}',
                          ),
                          Text(
                            DateFormat('MMM dd, yyyy').format(entry.timestamp),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonView() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _selectedEntries.map((entry) {
                return Container(
                  width: 300,
                  margin: const EdgeInsets.only(right: 16),
                  child: _buildComparisonCard(entry),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildComparisonCard(HistoryEntry entry) {
    final color = _getSegmentColor(entry.prediction.segmentId);
    final isDifferent = _selectedEntries
        .any((e) => e.prediction.segmentId != entry.prediction.segmentId);

    return Card(
      elevation: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
            ),
            child: Column(
              children: [
                Text(
                  entry.prediction.segmentName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${entry.prediction.confidence.toStringAsFixed(1)}%',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Customer Data',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const Divider(),
                _buildComparisonRow(
                  'Age',
                  entry.customer.age.toString(),
                  _hasAgeDifference(entry),
                ),
                _buildComparisonRow(
                  'Annual Income',
                  '\$${entry.customer.annualIncome.toStringAsFixed(0)}',
                  _hasIncomeDifference(entry),
                ),
                _buildComparisonRow(
                  'Spending Score',
                  entry.customer.spendingScore.toString(),
                  _hasSpendingDifference(entry),
                ),
                _buildComparisonRow(
                  'Purchase Frequency',
                  entry.customer.purchaseFrequency.toString(),
                  _hasFrequencyDifference(entry),
                ),
                _buildComparisonRow(
                  'Recency (days)',
                  entry.customer.recencyDays.toString(),
                  _hasRecencyDifference(entry),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Prediction',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const Divider(),
                _buildComparisonRow(
                  'Segment ID',
                  entry.prediction.segmentId.toString(),
                  isDifferent,
                ),
                _buildComparisonRow(
                  'Date',
                  DateFormat('MMM dd, yyyy').format(entry.timestamp),
                  false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonRow(String label, String value, bool highlight) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 13,
            ),
          ),
          Container(
            padding: highlight
                ? const EdgeInsets.symmetric(horizontal: 8, vertical: 2)
                : null,
            decoration: highlight
                ? BoxDecoration(
                    color: Colors.amber.shade100,
                    borderRadius: BorderRadius.circular(4),
                  )
                : null,
            child: Text(
              value,
              style: TextStyle(
                fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _hasAgeDifference(HistoryEntry entry) {
    return _selectedEntries.any((e) => e.customer.age != entry.customer.age);
  }

  bool _hasIncomeDifference(HistoryEntry entry) {
    return _selectedEntries
        .any((e) => e.customer.annualIncome != entry.customer.annualIncome);
  }

  bool _hasSpendingDifference(HistoryEntry entry) {
    return _selectedEntries
        .any((e) => e.customer.spendingScore != entry.customer.spendingScore);
  }

  bool _hasFrequencyDifference(HistoryEntry entry) {
    return _selectedEntries.any((e) =>
        e.customer.purchaseFrequency != entry.customer.purchaseFrequency);
  }

  bool _hasRecencyDifference(HistoryEntry entry) {
    return _selectedEntries
        .any((e) => e.customer.recencyDays != entry.customer.recencyDays);
  }
}
