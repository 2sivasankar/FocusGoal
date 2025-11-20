//signup_form.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/primary_button.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/user_details_validator.dart';
import '../../../../data/data_providers/auth_data_provider.dart';
import '../../../../core/widgets/global_banner.dart';

class SigninForm extends StatefulWidget {
  const SigninForm({super.key});

  @override
  State<SigninForm> createState() => _SigninFormState();
}

class _SigninFormState extends State<SigninForm> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for text fields
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;

  void _signin() async {
    if (_formKey.currentState!.validate()) {
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();

      final authProvider = AuthDataProvider();

      try {
        // Call Firebase signup function
        final user = await authProvider.signIn(
          email: email,
          password: password,
        );
        await FirebaseAuth.instance.currentUser?.reload();

        // Success message
        if (!mounted) return;

        GlobalBanner.show(
          context,
          message: 'Signin successful for ${user.email}. ',
          type: BannerType.success,
        );
        context.go('/home');
      } catch (e) {
        // Handle any Firebase error
        if (!mounted) return;

        GlobalBanner.show(
          context,
          message: "sign in failed :$e",
          type: BannerType.error,
        );
      }

      // For now, just show a message

      // Later, we'll connect this to Firebase or backend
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
          const SizedBox(height: 16),
          const Center(
            child: Text(
              'Sign in',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(height: 16),

          CustomTextField(
            controller: _emailController,
            label: "Enter your email",
            keyboardType: TextInputType.emailAddress,
            validator: UserDetailsValidator.email,
          ),
          const SizedBox(height: 16),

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
            validator: (value) =>
                value == null || value.isEmpty ? "Enter your password" : null,
          ),

          const SizedBox(height: 16),
          FractionallySizedBox(
            widthFactor: 0.75,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: PrimaryButton(
                    text: 'Sign in',
                    onPressed: _signin,
                    widthFactor: 0.75,
                    color: context.colors.primary,
                  ),
                ),

                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: TextButton(
                    onPressed: () => context.go('/signup'),
                    style: TextButton.styleFrom(
                      foregroundColor: context.colors.primary,
                      textStyle: context.text.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text(
                      "Don't have an account? Sign Up",
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => context.go('/forgot-password'),
                  child: const Text("Forgot Password?"),
                ),
              ],
            ),
          ),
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
              'Sign in with Google',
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
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
