import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/customer.dart';
import '../services/api_service.dart';
import '../services/history_service.dart';
import 'result_screen.dart';

class PredictScreen extends StatefulWidget {
  const PredictScreen({super.key});

  @override
  State<PredictScreen> createState() => _PredictScreenState();
}

class _PredictScreenState extends State<PredictScreen> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();
  final _historyService = HistoryService();

  final _ageController = TextEditingController();
  final _incomeController = TextEditingController();
  final _spendingScoreController = TextEditingController();
  final _purchaseFrequencyController = TextEditingController();
  final _recencyController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _ageController.dispose();
    _incomeController.dispose();
    _spendingScoreController.dispose();
    _purchaseFrequencyController.dispose();
    _recencyController.dispose();
    super.dispose();
  }

  Future<void> _predictSegment() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final customer = Customer(
        age: int.parse(_ageController.text.trim()),
        annualIncome: double.parse(_incomeController.text.trim()),
        spendingScore: int.parse(_spendingScoreController.text.trim()),
        purchaseFrequency: int.parse(_purchaseFrequencyController.text.trim()),
        recencyDays: int.parse(_recencyController.text.trim()),
      );

      final prediction = await _apiService.predictSegment(customer);

      // Save to history
      await _historyService.addToHistory(customer, prediction);

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ResultScreen(prediction: prediction),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Predict Segment'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Enter Customer Details',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: _ageController,
                    label: 'Age',
                    hint: 'Enter age (18-100)',
                    icon: Icons.cake,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter age';
                      }
                      final age = int.tryParse(value);
                      if (age == null || age < 18 || age > 100) {
                        return 'Enter valid age (18-100)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),
                  _buildTextField(
                    controller: _incomeController,
                    label: 'Annual Income',
                    hint: 'Enter annual income in dollars',
                    icon: Icons.attach_money,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter annual income';
                      }
                      final income = double.tryParse(value);
                      if (income == null || income < 0) {
                        return 'Enter valid income';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),
                  _buildTextField(
                    controller: _spendingScoreController,
                    label: 'Spending Score',
                    hint: 'Enter spending score (1-100)',
                    icon: Icons.shopping_cart,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter spending score';
                      }
                      final score = int.tryParse(value);
                      if (score == null || score < 1 || score > 100) {
                        return 'Enter valid score (1-100)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),
                  _buildTextField(
                    controller: _purchaseFrequencyController,
                    label: 'Purchase Frequency',
                    hint: 'Number of purchases per year',
                    icon: Icons.repeat,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter purchase frequency';
                      }
                      final frequency = int.tryParse(value);
                      if (frequency == null || frequency < 0) {
                        return 'Enter valid frequency';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),
                  _buildTextField(
                    controller: _recencyController,
                    label: 'Recency Days',
                    hint: 'Days since last purchase',
                    icon: Icons.calendar_today,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter recency days';
                      }
                      final days = int.tryParse(value);
                      if (days == null || days < 0) {
                        return 'Enter valid number of days';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _predictSegment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(16),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Predict Segment',
                            style: TextStyle(fontSize: 18),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      validator: validator,
    );
  }
}
