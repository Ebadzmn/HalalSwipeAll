import 'package:flutter/material.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_typography.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_textfield.dart';
import '../controller/signup_controller.dart';

class SignupFormWidget extends StatelessWidget {
  final SignupController controller;

  const SignupFormWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Form(
      key: controller.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomTextField(
            controller: controller.nameController,
            labelText: 'Full Name',
            hintText: 'e.g. Ayesha Rahman',
            prefixIcon: const Icon(
              Icons.person_rounded,
              color: AppColors.primaryBurgundy,
              size: 20,
            ),
          ),
          const SizedBox(height: 18),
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
            hintText: 'At least 6 characters',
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
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'By creating an account, you agree to our Terms of Service & Privacy Policy.',
              textAlign: TextAlign.center,
              style: AppTypography.helper(
                color: AppColors.mutedText.withValues(alpha: 0.8),
                fontSize: 12,
              ).copyWith(height: 1.35),
            ),
          ),
          const SizedBox(height: 24),
          CustomButton(
            text: 'Create Account',
            isLoading: controller.isLoading,
            onPressed: () => controller.signup(context),
          ),
        ],
      ),
    );
  }
}

