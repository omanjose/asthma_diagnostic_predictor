import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;

class ApiService {
  // Using a mock AI prediction service for demonstration
  // In production, replace with actual AI/ML API endpoint

  Future<Map<String, dynamic>> predictAsthmaRisk({
    required int age,
    required String gender,
    required List<String> symptoms,
    required int severityLevel,
  }) async {
    try {
      // Simulate AI prediction logic
      // In production, this would call an actual ML model API
      await Future.delayed(const Duration(seconds: 2));

      final riskScore = _calculateRiskScore(age, symptoms, severityLevel);
      final riskLevel = _determineRiskLevel(riskScore);
      final confidence = _calculateConfidence(symptoms.length);
      final recommendations = _generateRecommendations(riskLevel, symptoms);

      return {
        'success': true,
        'risk_score': riskScore,
        'risk_level': riskLevel,
        'confidence': confidence,
        'recommendations': recommendations,
        'timestamp': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Failed to get prediction: ${e.toString()}',
      };
    }
  }

  double _calculateRiskScore(int age, List<String> symptoms, int severityLevel) {
    double score = 0.0;

    // Age factor
    if (age < 5 || age > 65) score += 20;
    else if (age < 18) score += 15;
    else score += 10;

    // Symptoms factor
    score += symptoms.length * 8;

    // Severity factor
    score += severityLevel * 10;

    // Add some randomness for demonstration
    final random = Random();
    score += random.nextDouble() * 10;

    return (score > 100) ? 100 : score;
  }

  String _determineRiskLevel(double score) {
    if (score < 30) return 'Low';
    if (score < 60) return 'Moderate';
    if (score < 80) return 'High';
    return 'Critical';
  }

  double _calculateConfidence(int symptomCount) {
    final baseConfidence = 70.0;
    final symptomBonus = symptomCount * 5.0;
    final confidence = baseConfidence + symptomBonus;
    return (confidence > 95) ? 95 : confidence;
  }

  List<String> _generateRecommendations(String riskLevel, List<String> symptoms) {
    final List<String> recommendations = [];

    switch (riskLevel) {
      case 'Low':
        recommendations.addAll([
          'Continue regular monitoring of symptoms',
          'Maintain a healthy lifestyle with regular exercise',
          'Avoid known allergens and triggers',
          'Keep rescue inhaler accessible',
        ]);
        break;
      case 'Moderate':
        recommendations.addAll([
          'Schedule an appointment with your healthcare provider',
          'Review and update your asthma action plan',
          'Monitor peak flow readings daily',
          'Consider environmental control measures',
          'Keep a symptom diary',
        ]);
        break;
      case 'High':
        recommendations.addAll([
          'Consult your doctor as soon as possible',
          'Increase monitoring of symptoms',
          'Review medication adherence',
          'Avoid physical exertion until symptoms improve',
          'Have emergency contacts readily available',
        ]);
        break;
      case 'Critical':
        recommendations.addAll([
          'SEEK IMMEDIATE MEDICAL ATTENTION',
          'Use rescue inhaler as prescribed',
          'Do not delay emergency care',
          'Have someone accompany you to the hospital',
          'Bring your current medications list',
        ]);
        break;
    }

    // Add symptom-specific recommendations
    if (symptoms.contains('Wheezing')) {
      recommendations.add('Practice breathing exercises');
    }
    if (symptoms.contains('Chest tightness')) {
      recommendations.add('Use relaxation techniques');
    }

    return recommendations;
  }

  Future<Map<String, dynamic>> getHealthTips() async {
    // Simulated health tips
    return {
      'tips': [
        'Take your controller medications daily as prescribed',
        'Identify and avoid your asthma triggers',
        'Monitor your breathing and symptoms regularly',
        'Keep your living space clean and dust-free',
        'Stay up to date with flu and pneumonia vaccines',
        'Exercise regularly but know your limits',
        'Maintain a healthy weight',
        'Manage stress through relaxation techniques',
      ]
    };
  }
}