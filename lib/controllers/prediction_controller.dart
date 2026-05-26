import 'dart:convert';
import 'package:get/get.dart';
import '../core/database_helper.dart';
import '../data/api_service.dart';
import '../data/models/prediction_model.dart';
import 'auth_controller.dart';

class PredictionController extends GetxController {
  final ApiService _apiService = ApiService();
  final AuthController _authController = Get.find<AuthController>();

  final RxBool isLoading = false.obs;
  final RxList<PredictionModel> predictions = <PredictionModel>[].obs;
  final Rx<PredictionModel?> currentPrediction = Rx<PredictionModel?>(null);

  // Form data
  final RxInt age = 0.obs;
  final RxString gender = 'Male'.obs;
  final RxList<String> selectedSymptoms = <String>[].obs;
  final RxInt severityLevel = 1.obs;

  final List<String> availableSymptoms = [
    'Wheezing',
    'Shortness of breath',
    'Chest tightness',
    'Coughing',
    'Difficulty sleeping',
    'Fatigue',
    'Rapid breathing',
    'Frequent infections',
  ];

  @override
  void onInit() {
    super.onInit();
    loadPredictions();
  }

  Future<void> loadPredictions() async {
    try {
      if (_authController.currentUser.value != null) {
        final db = DatabaseHelper.instance;
        final results = await db.getUserPredictions(
          _authController.currentUser.value!.id,
        );

        predictions.value = results
            .map((map) => PredictionModel.fromMap(map))
            .toList();
      }
    } catch (e) {
      print('Error loading predictions: $e');
    }
  }

  Future<void> makePrediction() async {
    try {
      if (age.value <= 0) {
        Get.snackbar('Error', 'Please enter a valid age');
        return;
      }

      if (selectedSymptoms.isEmpty) {
        Get.snackbar('Error', 'Please select at least one symptom');
        return;
      }

      isLoading.value = true;

      final result = await _apiService.predictAsthmaRisk(
        age: age.value,
        gender: gender.value,
        symptoms: selectedSymptoms,
        severityLevel: severityLevel.value,
      );

      if (result['success'] == true) {
        final prediction = PredictionModel(
          userId: _authController.currentUser.value!.id,
          age: age.value,
          gender: gender.value,
          symptoms: jsonEncode(selectedSymptoms),
          severity: severityLevel.value.toString(),
          riskLevel: result['risk_level'],
          confidence: result['confidence'].toString(),
          recommendations: jsonEncode(result['recommendations']),
          createdAt: DateTime.now().toIso8601String(),
        );

        final db = DatabaseHelper.instance;
        final id = await db.savePrediction(prediction.toMap());

        currentPrediction.value = PredictionModel(
          id: id,
          userId: prediction.userId,
          age: prediction.age,
          gender: prediction.gender,
          symptoms: prediction.symptoms,
          severity: prediction.severity,
          riskLevel: prediction.riskLevel,
          confidence: prediction.confidence,
          recommendations: prediction.recommendations,
          createdAt: prediction.createdAt,
        );

        await loadPredictions();

        Get.snackbar(
          'Success',
          'Prediction completed successfully',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          'Error',
          result['error'] ?? 'Prediction failed',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to make prediction: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void toggleSymptom(String symptom) {
    if (selectedSymptoms.contains(symptom)) {
      selectedSymptoms.remove(symptom);
    } else {
      selectedSymptoms.add(symptom);
    }
  }

  Future<void> deletePrediction(int id) async {
    try {
      final db = DatabaseHelper.instance;
      await db.deletePrediction(id);
      await loadPredictions();

      Get.snackbar(
        'Success',
        'Prediction deleted',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete prediction',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void resetForm() {
    age.value = 0;
    gender.value = 'Male';
    selectedSymptoms.clear();
    severityLevel.value = 1;
    currentPrediction.value = null;
  }
}