//change_password_page.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/global_banner.dart';
import '../../../../core/utils/user_details_validator.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/primary_button.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();

  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _showOld = false;
  bool _showNew = false;
  bool _showConfirm = false;

  bool _loading = false;

  final auth = FirebaseAuth.instance;

  Future<void> _updatePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final user = auth.currentUser;
      if (user == null) throw "Not logged in";

      // 🔐 Re-authenticate user
      final cred = EmailAuthProvider.credential(
        email: user.email!,
        password: _oldPasswordController.text.trim(),
      );

      await user.reauthenticateWithCredential(cred);

      // 🔑 Update password
      await user.updatePassword(_newPasswordController.text.trim());

      if (!mounted) return;

      GlobalBanner.show(
        context,
        message: "Password updated successfully!",
        type: BannerType.success,
      );

      context.pop(); // go back to settings page
    } on FirebaseAuthException catch (e) {
      String errorMsg = "Error updating password.";

      if (e.code == "wrong-password") {
        errorMsg = "Old password is incorrect.";
      } else if (e.code == "weak-password") {
        errorMsg = "Password must be at least 6 characters.";
      }

      GlobalBanner.show(context, message: errorMsg, type: BannerType.error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _sendResetLink() async {
    final user = auth.currentUser;

    if (user == null) return;

    try {
      await auth.sendPasswordResetEmail(email: user.email!);

      GlobalBanner.show(
        context,
        message: "Reset link sent to ${user.email}",
        type: BannerType.success,
      );
    } catch (e) {
      GlobalBanner.show(
        context,
        message: "Failed to send reset link: $e",
        type: BannerType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Change Password"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CustomTextField(
                controller: _oldPasswordController,
                label: "Old Password",
                obscureText: !_showOld,
                suffixIcon: IconButton(
                  icon: Icon(
                    _showOld ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() => _showOld = !_showOld);
                  },
                ),
                validator: (value) => value == null || value.isEmpty
                    ? "Enter old password"
                    : null,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _newPasswordController,
                label: "New Password",
                obscureText: !_showNew,
                suffixIcon: IconButton(
                  icon: Icon(
                    _showNew ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() => _showNew = !_showNew);
                  },
                ),
                validator: UserDetailsValidator.password,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _confirmPasswordController,
                label: "Confirm Password",
                obscureText: !_showConfirm,
                suffixIcon: IconButton(
                  icon: Icon(
                    _showConfirm ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() => _showConfirm = !_showConfirm);
                  },
                ),
                validator: (value) => UserDetailsValidator.confirmPassword(
                  value,
                  _newPasswordController.text,
                ),
              ),
              const SizedBox(height: 24),

              PrimaryButton(
                text: _loading ? "Updating..." : "Update Password",
                widthFactor: 1,
                onPressed: _loading ? null : _updatePassword,
              ),

              Text(
                "OR",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 12),

              ElevatedButton.icon(
                onPressed: _sendResetLink,
                icon: const Icon(Icons.email),
                label: const Text("Send Reset Link to Email"),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
