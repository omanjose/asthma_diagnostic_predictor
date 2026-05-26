import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/database_helper.dart';
import '../data/models/user_model.dart';
import '../routes/app_routes.dart';

class AuthController extends GetxController {
  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isAuthenticated = false.obs;

  @override
  void onInit() {
    super.onInit();
    checkAuthStatus();
  }

  Future<void> checkAuthStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('user_id');

      if (userId != null) {
        final db = DatabaseHelper.instance;
        final dbInstance = await db.database;
        final result = await dbInstance.query(
          'users',
          where: 'id = ?',
          whereArgs: [userId],
        );

        if (result.isNotEmpty) {
          currentUser.value = UserModel.fromMap(result.first);
          isAuthenticated.value = true;
          Get.offAllNamed(Routes.HOME);
        }
      }
    } catch (e) {
      print('Error checking auth status: $e');
    }
  }

  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;

      if (email.isEmpty || password.isEmpty) {
        Get.snackbar(
          'Error',
          'Please fill in all fields',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      final db = DatabaseHelper.instance;
      final user = await db.authenticateUser(
        email: email,
        password: password,
      );

      if (user != null) {
        currentUser.value = UserModel.fromMap(user);
        isAuthenticated.value = true;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('user_id', user['id']);

        Get.offAllNamed(Routes.HOME);
        Get.snackbar(
          'Success',
          'Welcome back, ${user['name']}!',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          'Error',
          'Invalid email or password',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Login failed: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signup(String name, String email, String password) async {
    try {
      isLoading.value = true;

      if (name.isEmpty || email.isEmpty || password.isEmpty) {
        Get.snackbar(
          'Error',
          'Please fill in all fields',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      if (password.length < 6) {
        Get.snackbar(
          'Error',
          'Password must be at least 6 characters',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      final db = DatabaseHelper.instance;
      final user = await db.createUser(
        email: email,
        password: password,
        name: name,
      );

      if (user != null) {
        currentUser.value = UserModel.fromMap(user);
        isAuthenticated.value = true;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('user_id', user['id']);

        Get.offAllNamed(Routes.HOME);
        Get.snackbar(
          'Success',
          'Account created successfully!',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          'Error',
          'Email already exists',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Signup failed: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_id');

      currentUser.value = null;
      isAuthenticated.value = false;

      Get.offAllNamed(Routes.LOGIN);
      Get.snackbar(
        'Success',
        'Logged out successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Logout failed: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}