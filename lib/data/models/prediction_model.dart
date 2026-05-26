class PredictionModel {
  final int? id;
  final int userId;
  final int age;
  final String gender;
  final String symptoms;
  final String severity;
  final String riskLevel;
  final String confidence;
  final String recommendations;
  final String createdAt;

  PredictionModel({
    this.id,
    required this.userId,
    required this.age,
    required this.gender,
    required this.symptoms,
    required this.severity,
    required this.riskLevel,
    required this.confidence,
    required this.recommendations,
    required this.createdAt,
  });

  factory PredictionModel.fromMap(Map<String, dynamic> map) {
    return PredictionModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      age: map['age'] as int,
      gender: map['gender'] as String,
      symptoms: map['symptoms'] as String,
      severity: map['severity'] as String,
      riskLevel: map['risk_level'] as String,
      confidence: map['confidence'] as String,
      recommendations: map['recommendations'] as String,
      createdAt: map['created_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'age': age,
      'gender': gender,
      'symptoms': symptoms,
      'severity': severity,
      'risk_level': riskLevel,
      'confidence': confidence,
      'recommendations': recommendations,
      'created_at': createdAt,
    };
  }
}