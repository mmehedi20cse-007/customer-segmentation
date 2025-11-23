import 'segment.dart';

class Prediction {
  final int segmentId;
  final String segmentName;
  final double confidence;
  final Segment profile;
  final Map<String, dynamic> inputData;

  Prediction({
    required this.segmentId,
    required this.segmentName,
    required this.confidence,
    required this.profile,
    required this.inputData,
  });

  factory Prediction.fromJson(Map<String, dynamic> json) {
    print('Parsing prediction from JSON: $json');

    try {
      return Prediction(
        segmentId: json['segment_id'] as int,
        segmentName: json['segment_name'] as String,
        confidence: (json['confidence'] as num).toDouble(),
        profile: Segment.fromJson(json['profile'] as Map<String, dynamic>),
        inputData: Map<String, dynamic>.from(json['input_data'] ?? {}),
      );
    } catch (e) {
      print('Error parsing prediction: $e');
      print('JSON data: $json');
      rethrow;
    }
  }
}
