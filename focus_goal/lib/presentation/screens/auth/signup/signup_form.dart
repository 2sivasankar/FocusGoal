//signup_form.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/primary_button.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/user_details_validator.dart';
import '../../../../data/data_providers/auth_data_provider.dart';
import '../../../../core/widgets/global_banner.dart';

class SignupForm extends StatefulWidget {
  const SignupForm({super.key});

  @override
  State<SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<SignupForm> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for text fields
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isPasswordVisible = true;
  bool _isConfirmPasswordVisible = true;

  void _signup() async {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text.trim();
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();
      final authProvider = AuthDataProvider();

      // Later, we'll connect this to Firebase or backend
      try {
        // Call Firebase signup function
        final user = await authProvider.signUp(
          fullName: name,
          email: email,
          password: password,
        );
        // Success message
        if (!mounted) return;

        GlobalBanner.show(
          context,
          message:
              'Signup successful for ${user.email}. Check your email for verification!',
          type: BannerType.success,
        );
        context.go('/signin');
      } catch (e) {
        // Handle any Firebase error
        if (!mounted) return;

        GlobalBanner.show(
          context,
          message: "sign up failed :$e",
          type: BannerType.error,
        );
      }
    }
  }

  void _signUpWithGoogle() async {
    final authProvider = AuthDataProvider();

    try {
      final user = await authProvider.signInWithGoogle();

      if (mounted) {
        GlobalBanner.show(
          context,
          message: 'Welcome, ${user.displayName}!',
          type: BannerType.success,
        );
        context.go('/home'); // or wherever you want to redirect
      }
    } catch (e) {
      if (!mounted) return;
      GlobalBanner.show(
        context,
        message: 'Google Sign-In failed: $e',
        type: BannerType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,

        children: [
          const SizedBox(height: AppSpacing.m),
          Center(
            child: Text(
              'Sign Up',
              style: context.text.headlineMedium?.copyWith(
                color: context.colors.onSurface,
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.m),
          CustomTextField(
            controller: _nameController,
            label: "Enter your FullName",
            validator: UserDetailsValidator.fullName,
          ),
          const SizedBox(height: AppSpacing.m),
          CustomTextField(
            controller: _emailController,
            label: "Enter your email",
            keyboardType: TextInputType.emailAddress,
            validator: UserDetailsValidator.email,
          ),
          const SizedBox(height: AppSpacing.m),

          CustomTextField(
            controller: _passwordController,
            label: "Enter your password",
            obscureText: !_isPasswordVisible,
            suffixIcon: IconButton(
              onPressed: () {
                setState(() {
                  _isPasswordVisible = !_isPasswordVisible;
                });
              },
              icon: Icon(
                !_isPasswordVisible ? Icons.visibility_off : Icons.visibility,
              ),
            ),
            validator: UserDetailsValidator.password,
          ),

          const SizedBox(height: AppSpacing.m),
          CustomTextField(
            controller: _confirmPasswordController,
            label: "Re-enter your password",
            obscureText: !_isConfirmPasswordVisible,
            suffixIcon: IconButton(
              onPressed: () {
                setState(() {
                  _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                });
              },
              icon: Icon(
                !_isConfirmPasswordVisible
                    ? Icons.visibility_off
                    : Icons.visibility,
              ),
            ),
            validator: (value) => UserDetailsValidator.confirmPassword(
              value,
              _passwordController.text,
            ),
          ),
          const SizedBox(height: AppSpacing.m),

          FractionallySizedBox(
            widthFactor: 0.75,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: PrimaryButton(
                    text: 'Sign Up',
                    onPressed: _signup,
                    widthFactor: 0.75,
                    color: context.colors.primary,
                  ),
                ),

                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: TextButton(
                    onPressed: () => context.go('/signin'),
                    style: TextButton.styleFrom(
                      foregroundColor: context.colors.primary,
                      textStyle: context.text.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text(
                      'Already have an account? Login',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.m),

          // OR Divider section
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(child: Divider(thickness: 1)),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.0),
                child: Text("or"),
              ),
              Expanded(child: Divider(thickness: 1)),
            ],
          ),
          const SizedBox(height: AppSpacing.m),

          // 🔹 Google Sign-Up Button
          ElevatedButton.icon(
            onPressed: _signUpWithGoogle,
            icon: Image.asset(
              'assets/google_logo.png', // add this file in assets folder
              height: 24,
            ),
            label: const Text(
              'Sign Up with Google',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              minimumSize: const Size(280, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Colors.grey),
              ),
              elevation: 2,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
