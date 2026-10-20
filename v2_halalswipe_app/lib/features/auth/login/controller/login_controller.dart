import 'package:flutter/material.dart';
import '../../../../core/services/service_locator.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../routes/app_routes.dart';
import '../../../profile/data/user_repository.dart';

class LoginController extends ChangeNotifier {
  final StorageService _storageService = ServiceLocator.storageService;
  final UserRepository _userRepository = UserRepository(ServiceLocator.networkCaller);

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

  Future<void> login(BuildContext context) async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter both email and password'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _userRepository.login(
        email: email,
        password: password,
      );

      _isLoading = false;
      notifyListeners();

      if (response.isSuccess && response.data != null) {
        final data = response.data!['data'] ?? response.data!;
        final token = data['tokens']?['accessToken'] ?? data['token'];
        
        if (token != null) {
          await _storageService.saveToken(token.toString());
        }

        final userId = data['user']?['id'] ?? data['user']?['_id'];
        if (userId != null) {
          await _storageService.saveUserId(userId.toString());
        }

        final userObj = data['user'] as Map<String, dynamic>?;
        bool hasProfile = userObj?['hasProfile'] == true ||
            userObj?['isProfileCompleted'] == true ||
            (userObj?['wizardStepCompleted'] as num? ?? 0) >= 5;

        // Fetch fresh profile state to accurately check if user already finished setup
        try {
          final profileRes = await _userRepository.getProfile();
          if (profileRes.isSuccess && profileRes.data != null) {
            final pData = profileRes.data!['data'] ?? profileRes.data!;
            final isCompleted = pData['isCompleted'] == true ||
                (pData['wizardStepCompleted'] ?? 0) >= 5 ||
                ((pData['completedSteps'] as List?)?.length ?? 0) >= 5 ||
                ((pData['photos'] as List?)?.isNotEmpty == true && pData['gender'] != null);
            if (isCompleted) {
              hasProfile = true;
            }
          }
        } catch (_) {}

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Logged in successfully! Welcome back.'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Color(0xFF2E7D32),
            ),
          );

          // Route to Home discovery if profile is complete, otherwise resume onboarding
          if (hasProfile) {
            Navigator.of(context).pushReplacementNamed(AppRoutes.home);
          } else {
            Navigator.of(context).pushReplacementNamed(AppRoutes.profileSetup);
          }
        }
      } else {
        _errorMessage = response.message ?? 'Invalid email or password';
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_errorMessage!),
              behavior: SnackBarBehavior.floating,
              backgroundColor: const Color(0xFF8C1436),
            ),
          );
        }
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Connection error. Please try again.';
      notifyListeners();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_errorMessage!),
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFF8C1436),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
