import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/prediction_controller.dart';
import '../../routes/app_routes.dart';
import '../core/app_theme.dart';

class PredictionScreen extends StatelessWidget {
  PredictionScreen({super.key});

  final PredictionController controller = Get.find<PredictionController>();
  final TextEditingController ageController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Prediction'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader('Personal Information'),
              const SizedBox(height: 16),
              _buildAgeInput(context),
              const SizedBox(height: 20),
              _buildGenderSelector(),
              const SizedBox(height: 32),
              _buildSectionHeader('Symptoms'),
              const SizedBox(height: 16),
              _buildSymptomsSelector(),
              const SizedBox(height: 32),
              _buildSectionHeader('Severity Level'),
              const SizedBox(height: 16),
              _buildSeveritySlider(),
              const SizedBox(height: 40),
              _buildPredictButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppTheme.textPrimaryColor,
      ),
    );
  }

  Widget _buildAgeInput(BuildContext context) {
    return TextField(
      controller: ageController,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        labelText: 'Age',
        hintText: 'Enter your age',
        prefixIcon: Icon(Icons.cake_outlined),
      ),
      onChanged: (value) {
        final age = int.tryParse(value);
        if (age != null) {
          controller.age.value = age;
        }
      },
    );
  }

  Widget _buildGenderSelector() {
    return  Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildGenderOption('Male', Icons.male),
          ),
          Container(
            width: 1,
            height: 40,
            color: const Color(0xFFE0E0E0),
          ),
          Expanded(
            child: _buildGenderOption('Female', Icons.female),
          ),
          Container(
            width: 1,
            height: 40,
            color: const Color(0xFFE0E0E0),
          ),
          Expanded(
            child: _buildGenderOption('Other', Icons.transgender),
          ),
        ],

    ),);
  }

  Widget _buildGenderOption(String gender, IconData icon) {
    return Obx(() {
      final isSelected = controller.gender.value == gender;
      return GestureDetector(
        onTap: () => controller.gender.value = gender,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryColor.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected ? AppTheme.primaryColor : Colors.grey,
              ),
              const SizedBox(height: 4),
              Text(
                gender,
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected ? AppTheme.primaryColor : Colors.grey,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildSymptomsSelector() {
    return Obx(() => Wrap(
      spacing: 10,
      runSpacing: 10,
      children: controller.availableSymptoms.map((symptom) {
        final isSelected = controller.selectedSymptoms.contains(symptom);
        return GestureDetector(
          onTap: () => controller.toggleSymptom(symptom),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.primaryColor
                  : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? AppTheme.primaryColor
                    : const Color(0xFFE0E0E0),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isSelected)
                  const Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: Icon(
                      Icons.check_circle,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                Text(
                  symptom,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.textPrimaryColor,
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    ));
  }

  Widget _buildSeveritySlider() {
    return Obx(() => Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Mild', style: TextStyle(fontSize: 12, color: Colors.grey)),
            Text(
              'Level ${controller.severityLevel.value}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryColor,
              ),
            ),
            const Text('Severe', style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: AppTheme.primaryColor,
            inactiveTrackColor: AppTheme.primaryColor.withOpacity(0.2),
            thumbColor: AppTheme.primaryColor,
            overlayColor: AppTheme.primaryColor.withOpacity(0.2),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
          ),
          child: Slider(
            value: controller.severityLevel.value.toDouble(),
            min: 1,
            max: 5,
            divisions: 4,
            onChanged: (value) => controller.severityLevel.value = value.toInt(),
          ),
        ),
      ],
    ));
  }

  Widget _buildPredictButton(BuildContext context) {
    return Obx(() => SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: controller.isLoading.value
            ? null
            : () async {
          if (controller.age.value <= 0) {
            Get.snackbar('Error', 'Please enter a valid age');
            return;
          }
          if (controller.selectedSymptoms.isEmpty) {
            Get.snackbar('Error', 'Please select at least one symptom');
            return;
          }

          await controller.makePrediction();
          if (controller.currentPrediction.value != null) {
            Get.toNamed(Routes.RESULT);
          }
        },
        child: controller.isLoading.value
            ? const SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        )
            : const Text('Get Prediction'),
      ),
    ));
  }
}