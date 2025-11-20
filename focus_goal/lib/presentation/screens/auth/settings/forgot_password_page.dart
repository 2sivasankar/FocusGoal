import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/global_banner.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/primary_button.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailController = TextEditingController();
  bool _loading = false;

  Future<void> _sendResetEmail() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      GlobalBanner.show(
        context,
        message: "Please enter your email",
        type: BannerType.error,
      );
      return;
    }

    setState(() => _loading = true);

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);

      if (!mounted) return;

      GlobalBanner.show(
        context,
        message: "Password reset link sent to $email",
        type: BannerType.success,
      );

      context.go('/signin'); // go back to sign-in page
    } catch (e) {
      GlobalBanner.show(
        context,
        message: "Failed to send reset email: $e",
        type: BannerType.error,
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Reset Password")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "Enter your email and we will send you a password reset link.",
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),

            CustomTextField(
              controller: _emailController,
              label: "Enter your email",
              keyboardType: TextInputType.emailAddress,
            ),

            const SizedBox(height: 24),

            PrimaryButton(
              text: _loading ? "Sending..." : "Send Reset Link",
              widthFactor: 1,
              onPressed: _loading ? null : _sendResetEmail,
            ),
          ],
        ),
      ),
    );
  }
}
