import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/history_service.dart';
import '../services/export_service.dart';
import '../services/favorites_service.dart';
import 'result_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final HistoryService _historyService = HistoryService();
  final ExportService _exportService = ExportService();
  final FavoritesService _favoritesService = FavoritesService();
  List<HistoryEntry> _history = [];
  List<HistoryEntry> _filteredHistory = [];
  bool _isLoading = true;
  Set<String> _favorites = {};
  bool _showOnlyFavorites = false;

  // Filter states
  String _searchQuery = '';
  String? _selectedSegment;
  double _minConfidence = 0.0;
  DateTimeRange? _dateRange;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    final history = await _historyService.getHistory();
    final favorites = await _favoritesService.getFavorites();
    setState(() {
      _history = history;
      _favorites = favorites;
      _applyFilters();
      _isLoading = false;
    });
  }

  void _applyFilters() {
    _filteredHistory = _history.where((entry) {
      // Favorites filter
      if (_showOnlyFavorites && !_favorites.contains(entry.id)) {
        return false;
      }

      // Search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesSegment =
            entry.prediction.segmentName.toLowerCase().contains(query);
        final matchesAge = entry.customer.age.toString().contains(query);
        final matchesIncome =
            entry.customer.annualIncome.toString().contains(query);
        if (!matchesSegment && !matchesAge && !matchesIncome) return false;
      }

      // Segment filter
      if (_selectedSegment != null &&
          entry.prediction.segmentName != _selectedSegment) {
        return false;
      }

      // Confidence filter
      if (entry.prediction.confidence < _minConfidence) {
        return false;
      }

      // Date range filter
      if (_dateRange != null) {
        final entryDate = DateTime(
          entry.timestamp.year,
          entry.timestamp.month,
          entry.timestamp.day,
        );
        final startDate = DateTime(
          _dateRange!.start.year,
          _dateRange!.start.month,
          _dateRange!.start.day,
        );
        final endDate = DateTime(
          _dateRange!.end.year,
          _dateRange!.end.month,
          _dateRange!.end.day,
        );
        if (entryDate.isBefore(startDate) || entryDate.isAfter(endDate)) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Filters'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Segment',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String?>(
                  value: _selectedSegment,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: [
                    const DropdownMenuItem(
                        value: null, child: Text('All Segments')),
                    const DropdownMenuItem(
                        value: 'Budget Conscious',
                        child: Text('Budget Conscious')),
                    const DropdownMenuItem(
                        value: 'High Value Loyal',
                        child: Text('High Value Loyal')),
                    const DropdownMenuItem(
                        value: 'Potential Churners',
                        child: Text('Potential Churners')),
                    const DropdownMenuItem(
                        value: 'Premium Shoppers',
                        child: Text('Premium Shoppers')),
                  ],
                  onChanged: (value) {
                    setDialogState(() => _selectedSegment = value);
                  },
                ),
                const SizedBox(height: 16),
                const Text('Minimum Confidence',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Slider(
                  value: _minConfidence,
                  min: 0,
                  max: 100,
                  divisions: 20,
                  label: '${_minConfidence.toStringAsFixed(0)}%',
                  onChanged: (value) {
                    setDialogState(() => _minConfidence = value);
                  },
                ),
                Text('${_minConfidence.toStringAsFixed(0)}%',
                    textAlign: TextAlign.center),
                const SizedBox(height: 16),
                const Text('Date Range',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                      initialDateRange: _dateRange,
                    );
                    if (picked != null) {
                      setDialogState(() => _dateRange = picked);
                    }
                  },
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    _dateRange == null
                        ? 'Select Date Range'
                        : '${DateFormat('MMM d, y').format(_dateRange!.start)} - ${DateFormat('MMM d, y').format(_dateRange!.end)}',
                  ),
                ),
                if (_dateRange != null)
                  TextButton(
                    onPressed: () {
                      setDialogState(() => _dateRange = null);
                    },
                    child: const Text('Clear Date Range'),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedSegment = null;
                  _minConfidence = 0.0;
                  _dateRange = null;
                  _applyFilters();
                });
                Navigator.pop(context);
              },
              child: const Text('Reset'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() => _applyFilters());
                Navigator.pop(context);
              },
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteEntry(String id) async {
    await _historyService.deleteEntry(id);
    _loadHistory();
  }

  Future<void> _clearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear History'),
        content: const Text('Are you sure you want to clear all history?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _historyService.clearHistory();
      _loadHistory();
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
        title: const Text('Prediction History'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          if (_history.isNotEmpty)
            IconButton(
              icon: Icon(
                _showOnlyFavorites ? Icons.star : Icons.star_border,
                color: _showOnlyFavorites ? Colors.amber : Colors.white,
              ),
              onPressed: () {
                setState(() {
                  _showOnlyFavorites = !_showOnlyFavorites;
                  _applyFilters();
                });
              },
              tooltip: 'Show Favorites',
            ),
          if (_history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: _showFilterDialog,
              tooltip: 'Filters',
            ),
          if (_history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: () async {
                try {
                  await _exportService.exportHistoryToCsv();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('✓ History exported successfully'),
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
              },
              tooltip: 'Export to CSV',
            ),
          if (_history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: _clearAll,
              tooltip: 'Clear All',
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadHistory,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _history.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No prediction history',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your predictions will appear here',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 800),
                    child: Column(
                      children: [
                        // Search bar
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: 'Search by segment, age, or income...',
                              prefixIcon: const Icon(Icons.search),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () {
                                        setState(() {
                                          _searchQuery = '';
                                          _applyFilters();
                                        });
                                      },
                                    )
                                  : null,
                            ),
                            onChanged: (value) {
                              setState(() {
                                _searchQuery = value;
                                _applyFilters();
                              });
                            },
                          ),
                        ),
                        // Filter chips
                        if (_selectedSegment != null ||
                            _minConfidence > 0 ||
                            _dateRange != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            height: 50,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                if (_selectedSegment != null)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: Chip(
                                      label: Text('Segment: $_selectedSegment'),
                                      onDeleted: () {
                                        setState(() {
                                          _selectedSegment = null;
                                          _applyFilters();
                                        });
                                      },
                                    ),
                                  ),
                                if (_minConfidence > 0)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: Chip(
                                      label: Text(
                                          'Confidence ≥ ${_minConfidence.toStringAsFixed(0)}%'),
                                      onDeleted: () {
                                        setState(() {
                                          _minConfidence = 0.0;
                                          _applyFilters();
                                        });
                                      },
                                    ),
                                  ),
                                if (_dateRange != null)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: Chip(
                                      label: Text(
                                        '${DateFormat('MMM d').format(_dateRange!.start)} - ${DateFormat('MMM d').format(_dateRange!.end)}',
                                      ),
                                      onDeleted: () {
                                        setState(() {
                                          _dateRange = null;
                                          _applyFilters();
                                        });
                                      },
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        // Results count
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          child: Row(
                            children: [
                              Text(
                                '${_filteredHistory.length} of ${_history.length} predictions',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // List
                        Expanded(
                          child: _filteredHistory.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.search_off,
                                        size: 64,
                                        color: Colors.grey[400],
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'No matching predictions',
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : ListView.builder(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  itemCount: _filteredHistory.length,
                                  itemBuilder: (context, index) {
                                    final entry = _filteredHistory[index];
                                    final color = _getSegmentColor(
                                        entry.prediction.segmentId);

                                    return Card(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      child: ListTile(
                                        leading: CircleAvatar(
                                          backgroundColor: color,
                                          child: Icon(
                                            _getSegmentIcon(
                                                entry.prediction.segmentId),
                                            color: Colors.white,
                                          ),
                                        ),
                                        title: Text(
                                          entry.prediction.segmentName,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                        subtitle: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const SizedBox(height: 4),
                                            Text(
                                              'Age: ${entry.customer.age}, Income: \$${entry.customer.annualIncome.toStringAsFixed(0)}',
                                            ),
                                            Text(
                                              DateFormat(
                                                      'MMM dd, yyyy - hh:mm a')
                                                  .format(entry.timestamp),
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                          ],
                                        ),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              icon: Icon(
                                                _favorites.contains(entry.id)
                                                    ? Icons.star
                                                    : Icons.star_border,
                                                color: _favorites
                                                        .contains(entry.id)
                                                    ? Colors.amber
                                                    : Colors.grey,
                                              ),
                                              onPressed: () async {
                                                await _favoritesService
                                                    .toggleFavorite(entry.id);
                                                final favorites =
                                                    await _favoritesService
                                                        .getFavorites();
                                                setState(() {
                                                  _favorites = favorites;
                                                });
                                              },
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: color.withOpacity(0.2),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                '${entry.prediction.confidence.toStringAsFixed(1)}%',
                                                style: TextStyle(
                                                  color: color,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete,
                                                  size: 20),
                                              onPressed: () =>
                                                  _deleteEntry(entry.id),
                                              color: Colors.red,
                                            ),
                                          ],
                                        ),
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  ResultScreen(
                                                prediction: entry.prediction,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}
