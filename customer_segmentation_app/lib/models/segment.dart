class Segment {
  final int segmentId;
  final String segmentName;
  final int count;
  final double avgAge;
  final double avgIncome;
  final double avgSpendingScore;
  final double avgPurchaseFrequency;
  final double avgRecencyDays;

  Segment({
    required this.segmentId,
    required this.segmentName,
    required this.count,
    required this.avgAge,
    required this.avgIncome,
    required this.avgSpendingScore,
    required this.avgPurchaseFrequency,
    required this.avgRecencyDays,
  });

  factory Segment.fromJson(Map<String, dynamic> json) {
    try {
      return Segment(
        segmentId: json['segment_id'] as int,
        segmentName: json['segment_name'] as String,
        count: json['count'] as int,
        avgAge: (json['avg_age'] as num).toDouble(),
        avgIncome: (json['avg_income'] as num).toDouble(),
        avgSpendingScore: (json['avg_spending_score'] as num).toDouble(),
        avgPurchaseFrequency:
            (json['avg_purchase_frequency'] as num).toDouble(),
        avgRecencyDays: (json['avg_recency_days'] as num).toDouble(),
      );
    } catch (e) {
      print('Error parsing segment: $e');
      print('JSON data: $json');
      rethrow;
    }
  }
}
