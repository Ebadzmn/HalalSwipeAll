import 'package:flutter/material.dart';
import '../../../core/services/service_locator.dart';
import '../../../core/services/socket_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../routes/app_routes.dart';
import '../../profile/data/user_repository.dart';
import '../../profile_setup/controller/profile_setup_controller.dart';
import '../../verification_gatekeeper/page/under_review_page.dart';

class SplashController extends ChangeNotifier {
  final StorageService _storageService = ServiceLocator.storageService;
  final UserRepository _userRepository = UserRepository(ServiceLocator.networkCaller);

  Future<void> init(BuildContext context) async {
    await Future.delayed(const Duration(milliseconds: 1800));
    if (!context.mounted) return;

    if (_storageService.hasToken) {
      SocketService().connect();
      try {
        // Validate token with backend and check profile completeness
        final profileRes = await _userRepository.getProfile();
        if (profileRes.isSuccess && profileRes.data != null) {
          final data = profileRes.data!['data'] ?? profileRes.data!;
          if (data is Map) {
            ProfileSetupController().applyProfileJson(Map<String, dynamic>.from(data));
          }
          final isCompleted = data['isCompleted'] == true ||
              (data['wizardStepCompleted'] ?? 0) >= 5 ||
              ((data['completedSteps'] as List?)?.length ?? 0) >= 5 ||
              ((data['photos'] as List?)?.isNotEmpty == true && data['gender'] != null);
          final verificationStatus = (data['verificationStatus'] as String?)?.toUpperCase() ?? 'UNVERIFIED';
          final rejectionReason = data['rejectionReason'] as String?;

          if (context.mounted) {
            if (verificationStatus == 'PENDING_REVIEW') {
              Navigator.of(context).pushReplacementNamed(AppRoutes.underReview);
            } else if (verificationStatus == 'REJECTED') {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => UnderReviewPage(
                    isRejected: true,
                    rejectionReason: rejectionReason ?? 'Please re-upload clear verification documents.',
                  ),
                ),
              );
            } else if (isCompleted) {
              Navigator.of(context).pushReplacementNamed(AppRoutes.home);
            } else {
              Navigator.of(context).pushReplacementNamed(AppRoutes.profileSetup);
            }
          }
          return;
        } else if (profileRes.statusCode == 401 || profileRes.statusCode == 404) {
          // Token expired, invalid, or non-member account
          await _storageService.clearSession();
          ProfileSetupController().reset();
          if (context.mounted) {
            Navigator.of(context).pushReplacementNamed(AppRoutes.login);
          }
          return;
        }
      } catch (_) {
        // Network timeout / offline fallback -> Route to home if token exists
        if (context.mounted) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.home);
        }
        return;
      }

      if (context.mounted) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.home);
      }
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.welcome);
    }
  }
}
