class Customer {
  final int? id;
  final int age;
  final double annualIncome;
  final int spendingScore;
  final int purchaseFrequency;
  final int recencyDays;

  Customer({
    this.id,
    required this.age,
    required this.annualIncome,
    required this.spendingScore,
    required this.purchaseFrequency,
    required this.recencyDays,
  });

  Map<String, dynamic> toJson() {
    return {
      'age': age,
      'annual_income': annualIncome,
      'spending_score': spendingScore,
      'purchase_frequency': purchaseFrequency,
      'recency_days': recencyDays,
    };
  }

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'],
      age: json['age'],
      annualIncome: (json['annual_income'] as num).toDouble(),
      spendingScore: json['spending_score'],
      purchaseFrequency: json['purchase_frequency'],
      recencyDays: json['recency_days'],
    );
  }
}
