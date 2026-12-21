import 'package:flutter/material.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_typography.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_textfield.dart';
import '../controller/login_controller.dart';
import '../../forgot_password/page/forgot_password_page.dart';

class LoginFormWidget extends StatelessWidget {
  final LoginController controller;

  const LoginFormWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Form(
      key: controller.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomTextField(
            controller: controller.emailController,
            labelText: 'Email Address',
            hintText: 'name@example.com',
            keyboardType: TextInputType.emailAddress,
            prefixIcon: const Icon(
              Icons.email_rounded,
              color: AppColors.primaryBurgundy,
              size: 20,
            ),
          ),
          const SizedBox(height: 18),
          CustomTextField(
            controller: controller.passwordController,
            labelText: 'Password',
            hintText: '••••••••',
            obscureText: controller.obscurePassword,
            prefixIcon: const Icon(
              Icons.lock_rounded,
              color: AppColors.primaryBurgundy,
              size: 20,
            ),
            suffixIcon: IconButton(
              icon: Icon(
                controller.obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                color: AppColors.mutedText,
                size: 20,
              ),
              onPressed: controller.togglePasswordVisibility,
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ForgotPasswordPage(
                    initialEmail: controller.emailController.text.trim(),
                  ),
                ),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Forgot Password?',
                style: AppTypography.navigation(
                  color: AppColors.primaryBurgundy,
                  fontSize: 13,
                  isSelected: true,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 24),
          CustomButton(
            text: 'Sign In',
            isLoading: controller.isLoading,
            onPressed: () => controller.login(context),
          ),
        ],
      ),
    );
  }
}

