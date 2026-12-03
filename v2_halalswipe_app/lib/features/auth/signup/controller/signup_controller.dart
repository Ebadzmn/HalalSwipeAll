import 'package:flutter/material.dart';
import '../../../../core/services/service_locator.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../routes/app_routes.dart';
import '../../../profile/data/user_repository.dart';
import '../../../profile_setup/controller/profile_setup_controller.dart';

class SignupController extends ChangeNotifier {
  final StorageService _storageService = ServiceLocator.storageService;
  final UserRepository _userRepository = UserRepository(ServiceLocator.networkCaller);

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _obscurePassword = true;
  bool get obscurePassword => _obscurePassword;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  Future<void> signup(BuildContext context) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _userRepository.register(
        fullName: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      _isLoading = false;
      notifyListeners();

      if (response.isSuccess && response.data != null) {
        await _storageService.clearSession();
        ProfileSetupController().reset();
        ProfileSetupController().fullName = nameController.text.trim();

        final data = response.data?['data'] ?? response.data;
        final token = data?['tokens']?['accessToken'] ??
            data?['token'] ??
            response.data?['tokens']?['accessToken'] ??
            response.data?['token'];
        if (token != null) {
          await _storageService.saveToken(token.toString());
        }

        final userId = data?['user']?['id'] ?? data?['user']?['_id'];
        if (userId != null) {
          await _storageService.saveUserId(userId.toString());
        }

        if (context.mounted) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.profileSetup);
        }
      } else {
        _errorMessage = response.message ?? 'Registration failed. Please check inputs.';
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(_errorMessage!)),
          );
        }
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'An unexpected error occurred';
      notifyListeners();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_errorMessage!)),
        );
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
