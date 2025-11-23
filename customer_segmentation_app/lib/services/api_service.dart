import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/customer.dart';
import '../models/segment.dart';
import '../models/prediction.dart';

class ApiService {
  // Change this to your computer's IP address when testing on a real device
  // For emulator, use 10.0.2.2
  static const String baseUrl = 'http://localhost:5000';

  // Health check
  Future<bool> healthCheck() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/health'),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['status'] == 'healthy';
      }
      return false;
    } catch (e) {
      print('Health check error: $e');
      return false;
    }
  }

  // Get all segments
  Future<List<Segment>> getSegments() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/segments'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          final segments = (data['segments'] as List)
              .map((segment) => Segment.fromJson(segment))
              .toList();
          return segments;
        }
      }
      throw Exception('Failed to load segments');
    } catch (e) {
      print('Get segments error: $e');
      rethrow;
    }
  }

  // Predict customer segment
  Future<Prediction> predictSegment(Customer customer) async {
    try {
      print('Sending request to: $baseUrl/predict');
      print('Request body: ${json.encode(customer.toJson())}');

      final response = await http.post(
        Uri.parse('$baseUrl/predict'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(customer.toJson()),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          final predictionData = Map<String, dynamic>.from(data['prediction']);
          if (data.containsKey('input_data')) {
            predictionData['input_data'] = data['input_data'];
          }
          print('Prediction data: $predictionData');
          return Prediction.fromJson(predictionData);
        }
      }
      throw Exception('Failed to predict segment: ${response.body}');
    } catch (e) {
      print('Predict segment error: $e');
      rethrow;
    }
  }

  // Batch predict
  Future<List<Map<String, dynamic>>> batchPredict(
      List<Customer> customers) async {
    try {
      final customersJson =
          customers.map((customer) => customer.toJson()).toList();

      final response = await http.post(
        Uri.parse('$baseUrl/batch-predict'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'customers': customersJson}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return List<Map<String, dynamic>>.from(data['predictions']);
        }
      }
      throw Exception('Failed to batch predict');
    } catch (e) {
      print('Batch predict error: $e');
      rethrow;
    }
  }
}
