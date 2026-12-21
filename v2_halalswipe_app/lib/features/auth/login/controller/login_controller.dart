import 'package:flutter/material.dart';
import '../../../../core/services/service_locator.dart';
import '../../../../core/services/socket_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../routes/app_routes.dart';
import '../../../profile/data/user_repository.dart';
import '../../../profile_setup/controller/profile_setup_controller.dart';
import '../../../verification_gatekeeper/page/under_review_page.dart';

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
        final userObj = data['user'] as Map<String, dynamic>?;
        final String role = (userObj?['role']?.toString() ?? 'USER').toUpperCase();

        if (role == 'ADMIN' || role == 'MODERATOR') {
          _errorMessage = 'Admin accounts must sign in on the HalalSwipe Admin Web Dashboard.';
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(_errorMessage!),
                behavior: SnackBarBehavior.floating,
                backgroundColor: const Color(0xFF8C1436),
              ),
            );
          }
          return;
        }

        await _storageService.clearSession();
        ProfileSetupController().reset();

        final token = data['tokens']?['accessToken'] ?? data['token'];
        if (token != null) {
          await _storageService.saveToken(token.toString());
          SocketService().connect();
        }

        final userId = userObj?['id'] ?? userObj?['_id'];
        if (userId != null) {
          await _storageService.saveUserId(userId.toString());
        }

        bool hasProfile = userObj?['hasProfile'] == true ||
            userObj?['isProfileCompleted'] == true ||
            (userObj?['wizardStepCompleted'] as num? ?? 0) >= 5;
        String verificationStatus =
            (userObj?['verificationStatus']?.toString() ?? 'UNVERIFIED').toUpperCase();
        String? rejectionReason;

        // Fetch fresh profile state to initialize gender/profile and verify onboarding status
        try {
          final profileRes = await _userRepository.getProfile();
          if (profileRes.isSuccess && profileRes.data != null) {
            final pData = profileRes.data!['data'] ?? profileRes.data!;
            if (pData is Map) {
              ProfileSetupController().applyProfileJson(Map<String, dynamic>.from(pData));
            }
            verificationStatus =
                (pData['verificationStatus']?.toString() ?? verificationStatus).toUpperCase();
            rejectionReason = pData['rejectionReason']?.toString();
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

          if (verificationStatus == 'PENDING_REVIEW') {
            Navigator.of(context).pushReplacementNamed(AppRoutes.underReview);
          } else if (verificationStatus == 'REJECTED') {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => UnderReviewPage(
                  isRejected: true,
                  rejectionReason:
                      rejectionReason ?? 'Please re-upload clear verification documents.',
                ),
              ),
            );
          } else if (hasProfile) {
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
