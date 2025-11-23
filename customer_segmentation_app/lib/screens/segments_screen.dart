import 'package:flutter/material.dart';
import '../models/segment.dart';
import '../services/api_service.dart';

class SegmentsScreen extends StatefulWidget {
  const SegmentsScreen({super.key});

  @override
  State<SegmentsScreen> createState() => _SegmentsScreenState();
}

class _SegmentsScreenState extends State<SegmentsScreen> {
  final _apiService = ApiService();
  List<Segment>? _segments;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSegments();
  }

  Future<void> _loadSegments() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final segments = await _apiService.getSegments();
      setState(() {
        _segments = segments;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Segments'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadSegments,
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading segments...'),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 60,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Error: $_error',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadSegments,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_segments == null || _segments!.isEmpty) {
      return const Center(
        child: Text('No segments found'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: _segments!.length,
      itemBuilder: (context, index) {
        final segment = _segments![index];
        return _buildSegmentCard(segment);
      },
    );
  }

  Widget _buildSegmentCard(Segment segment) {
    final color = _getSegmentColor(segment.segmentId);
    final icon = _getSegmentIcon(segment.segmentId);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: color,
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(
          segment.segmentName,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text('${segment.count} customers'),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildStatRow(
                  'Average Age',
                  '${segment.avgAge.toStringAsFixed(1)} years',
                  Icons.cake,
                ),
                const Divider(),
                _buildStatRow(
                  'Average Income',
                  '\$${segment.avgIncome.toStringAsFixed(0)}',
                  Icons.attach_money,
                ),
                const Divider(),
                _buildStatRow(
                  'Average Spending Score',
                  '${segment.avgSpendingScore.toStringAsFixed(1)}/100',
                  Icons.shopping_cart,
                ),
                const Divider(),
                _buildStatRow(
                  'Average Purchase Frequency',
                  '${segment.avgPurchaseFrequency.toStringAsFixed(1)} per year',
                  Icons.repeat,
                ),
                const Divider(),
                _buildStatRow(
                  'Average Recency',
                  '${segment.avgRecencyDays.toStringAsFixed(1)} days',
                  Icons.calendar_today,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value, IconData icon) {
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
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
